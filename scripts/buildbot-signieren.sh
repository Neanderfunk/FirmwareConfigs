#!/bin/bash
#
# Buildbot-Signatur an die Manifeste eines Sackgassen-Laufs, wie sie der
# 2025.1-Bau (build.sh, esign) nach "make manifest" setzt.
#
#   scripts/buildbot-signieren.sh <SBRANCH> [RELBRANCH]   (Vorgabe: sackgasse)
#
# Nimmt jedes images/<SBRANCH>/*/sysupgrade/<RELBRANCH>.manifest und haengt die
# Signatur mit buildkeys/untrustworthy-buildbot-signkey.priv an, wenn noch
# keine gueltige Buildbot-Signatur darin steht. Ein zweiter Aufruf aendert also
# nichts, und ein einzeln nachgebautes Template bekommt seine Signatur, ohne
# dass die anderen doppelt unterschrieben werden.
#
# Laeuft auf dem Buildhost, nicht im Container: ecdsautils gibt es fuer
# Ubuntu 20.04 nicht als Paket. build-local.sh ruft es nach dem Container auf.
#
# Der Buildbot-Schluessel ist absichtlich oeffentlich und zaehlt als eine von
# good_signatures = 4; fuers Feld braucht es dazu zwei Menschen und den
# Ort-Schluessel Neanderfunk.

set -o errexit -o nounset -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
[ $# -ge 1 ] || { echo "Aufruf: $0 <SBRANCH> [RELBRANCH]" >&2; exit 2; }
SB="$1"
RB="${2:-sackgasse}"
KEY="$ROOT/buildkeys/untrustworthy-buildbot-signkey.priv"
PUB="$(cat "$ROOT/buildkeys/untrustworthy-buildbot-signkey.pub")"

for w in ecdsasign ecdsaverify; do
  command -v "$w" >/dev/null || { echo "$w fehlt (Paket ecdsautils), Manifeste von $SB nicht signiert" >&2; exit 1; }
done
[ -d "$ROOT/images/$SB" ] || { echo "images/$SB gibt es nicht" >&2; exit 1; }

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

neu=0; schon=0
shopt -s nullglob
for m in "$ROOT/images/$SB"/*/sysupgrade/"$RB.manifest"; do
  # oberer Teil = signierter Text, unterer = Signaturen (wie gluon/contrib/sign.sh)
  awk -v o="$TMP/oben" -v u="$TMP/unten" \
    'BEGIN { s = 0; printf "" > o; printf "" > u }
     /^---$/ && !s { s = 1; next }
     { if (s) print > u; else print > o }' "$m"
  hat=0
  while IFS= read -r sig; do
    [ -n "$sig" ] || continue
    if ecdsaverify -p "$PUB" -s "$sig" "$TMP/oben" 2>/dev/null; then hat=1; break; fi
  done < "$TMP/unten"
  if [ "$hat" = 1 ]; then schon=$((schon + 1)); continue; fi
  sig="$(ecdsasign "$TMP/oben" < "$KEY")"
  ecdsaverify -p "$PUB" -s "$sig" "$TMP/oben" \
    || { echo "Signatur fuer $m laesst sich nicht pruefen" >&2; exit 1; }
  { cat "$TMP/oben"; echo ---; cat "$TMP/unten"; echo "$sig"; } > "$m.neu"
  mv "$m.neu" "$m"
  neu=$((neu + 1))
done

echo "Buildbot-Signatur $SB/$RB: $neu neu, $schon hatten sie schon"
[ $((neu + schon)) -gt 0 ] || { echo "kein $RB.manifest unter images/$SB" >&2; exit 1; }
