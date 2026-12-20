#!/bin/bash
#
# Bau der Sackgasse (Gluon 2021.1 / OpenWrt 19.07) im Docker-Container
# (Anleitung: docs/bauen.md). Das ParallelBuildsystem baut 2021.1 nicht; sein
# scripts/bau ruft fuer die Sackgasse dieses Skript auf.
#
#   scripts/build-local.sh <template> [target ...]   (ohne Target: targets.conf)
#   scripts/build-local.sh --alle [target ...]        alle aktiven Zeilen aus
#                                                     sites.nefall.sackgasse
#   scripts/build-local.sh --nur-site --alle|<template>
#                  nur die site-Dateien eines fertigen Laufs nachtragen (SBRANCH
#                  = dieser Lauf), ohne Gluon anzufassen; Checkout auf dem Stand
#                  des Laufs. Seit 27.11.2026 macht das jeder Bau selbst.
#
# Feldbau (alle Domains): SBRANCH=26MMDDHHsg RELBRANCH=sackgasse \
#           scripts/build-local.sh --alle
#
# Beispiel: SBRANCH=24100416bro RELBRANCH=broken \
#           EXTRA_SSH_KEY=~/.ssh/id_rsa_sackgasse.pub \
#           scripts/build-local.sh 21_dias-key ar71xx-tiny
#
# Umgebung:
#   SBRANCH        Release-Name (Vorgabe: 24<MMDDHH>bro, Jahr "verschoben", damit
#                  kein Feldknoten es als neuer ansieht als 24111216sackgasse).
#                  Umgekehrt flasht der Autoupdater einen Testknoten mit Branch
#                  sackgasse auf 24111216sackgasse zurueck (an einem Testknoten 04.10.2026
#                  passiert): am Testknoten nach dem Flash den Autoupdater
#                  abschalten. Ein Release fuers Feld braucht einen Namen, der
#                  ueber 24111216sackgasse sortiert (echtes Jahr, 26...).
#   RELBRANCH      Autoupdater-Branch und Spalte 1 der sites-Zeile (Vorgabe broken).
#                  Mit RELBRANCH=sackgasse muss SBRANCH ueber 24111216sackgasse
#                  sortieren, sonst bricht das Skript ab.
#   EXTRA_SSH_KEY  weitere Public-Key-Datei, wird nur lokal eingebacken. Jede
#                  Zeile ssh-rsa oder ssh-ed25519 kommt hinein, andere fallen mit
#                  Warnung heraus (dropbear 2020.81 ohne ECDSA)
#   JOBS           make -j (Vorgabe: Kerne)
#   POST_HOOK      Skript unter $ROOT, das nach den post-update-Patches im
#                  gluon/-Verzeichnis laeuft (A/B-Testbauten, z. B. Puffergroessen;
#                  local-hooks/ ist nicht in Git)
#
# Ablauf (cwd im Container = gluon/), mit --alle Schritte 1 und 3-5 einmal:
#   1. Gluon am Pin aus build.conf klonen, Patch-Repos aus patchrepos klonen
#   2. Site aus templates/<template> + Zeile in sites.nefall.sackgasse bauen
#   3. git am patches/0001 (WR841 8M/16M, legt einen OpenWrt-Patch an)
#   4. apply.sh pre-update je Patch-Repo, make update
#   5. alte Patches aus patches/ (kernelswapon,
#      preservechannels), apply.sh post-update je Patch-Repo
#   6. make je Target (BROKEN=1, V=s), make manifest, site-Dateien nach
#      images/<SBRANCH>/<template>/site/ (wie im 2025.1-Bau)
#      Logs: build-<SBRANCH>-<template>-<target>.log; mit --alle laeuft es bei
#      einem Fehler mit der naechsten Domain weiter, Zusammenfassung am Ende
#      und in images/<SBRANCH>/build-summary.txt.
#   7. ausserhalb des Containers: scripts/buildbot-signieren.sh setzt die
#      Buildbot-Signatur in jedes <RELBRANCH>.manifest des Laufs, das noch
#      keine hat (wie esign im 2025.1-Bau). Braucht ecdsautils auf dem Host.

set -o errexit -o nounset -o pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ "${IN_CONTAINER:-}" != 1 ]; then
  [ $# -ge 1 ] || { echo "Aufruf: $0 <template> [target ...]" >&2; exit 2; }
  EXTRA=()
  if [ -n "${EXTRA_SSH_KEY:-}" ]; then
    EXTRA_SSH_KEY="$(readlink -f "$EXTRA_SSH_KEY")"
    EXTRA=(-v "$EXTRA_SSH_KEY:/extra-ssh-key.pub:ro" -e EXTRA_SSH_KEY=/extra-ssh-key.pub)
  fi
  SBRANCH="${SBRANCH:-24$(date +%m%d%H)bro}"
  RELBRANCH="${RELBRANCH:-broken}"
  # Buildbot-Signatur (Schritt 7) laeuft hier draussen, im Container gibt es
  # kein ecdsautils. Fehlt es, gleich abbrechen statt nach Stunden.
  SIGNIEREN=1
  [ "$1" = --nur-site ] && SIGNIEREN=0
  if [ "$SIGNIEREN" = 1 ]; then
    for w in ecdsasign ecdsaverify; do
      command -v "$w" >/dev/null || { echo "$w fehlt (Paket ecdsautils), gebraucht fuer die Buildbot-Signatur" >&2; exit 1; }
    done
  fi
  # Nur ein Lauf je Baum: gluon/ wird zu Beginn ausgecheckt und gereinigt, ein
  # zweiter Lauf zerstoert den ersten. Die Sperre haelt diese Shell (fd 9), der
  # docker-Client erbt sie.
  exec 9>"$ROOT/build.lock"
  flock -n 9 || { echo "In $ROOT laeuft schon ein Bau (build.lock): dessen Ende abwarten oder einen zweiten Baum klonen" >&2; exit 1; }
  # Optionale lokale Patch-Repos (patchrepos.local, nicht in Git, gleiche Form
  # wie patchrepos): hier draussen holen, im Container gibt es keinen
  # SSH-Zugang. Drinnen wird nur noch der ausgecheckte Stand geprueft.
  if [ "$1" != --nur-site ] && [ -f "$ROOT/patchrepos.local" ]; then
    (
      PATCHREPOS=""
      . "$ROOT/patchrepos.local"
      for r in $PATCHREPOS; do
        R=${r^^}; repo_var="PATCHREPO_${R}_REPO"; commit_var="PATCHREPO_${R}_COMMIT"
        d="$ROOT/patch-repos/$r"
        [ -d "$d/.git" ] || git clone -q "${!repo_var}" "$d"
        git -C "$d" fetch -q origin
        git -C "$d" checkout -q -f "${!commit_var}"
      done
    ) || { echo "patchrepos.local: Patch-Repo holen fehlgeschlagen" >&2; exit 1; }
  fi
  rc=0
  docker run --rm -u "$(id -u):$(id -g)" -e HOME=/tmp -e IN_CONTAINER=1 \
    -e SBRANCH="$SBRANCH" -e RELBRANCH="$RELBRANCH" \
    -e JOBS="${JOBS:-$(nproc)}" -e POST_HOOK="${POST_HOOK:-}" "${EXTRA[@]}" \
    -v "$ROOT:$ROOT" -w "$ROOT" nf-gluon2021-build "$ROOT/scripts/build-local.sh" "$@" || rc=$?
  # 7. auch nach einem Fehler: was fertig ist, bekommt seine Signatur
  if [ "$SIGNIEREN" = 1 ] && [ -d "$ROOT/images/$SBRANCH" ]; then
    "$ROOT/scripts/buildbot-signieren.sh" "$SBRANCH" "$RELBRANCH" || { [ "$rc" != 0 ] || rc=1; }
  fi
  exit "$rc"
fi

NURSITE=0
if [ "$1" = --nur-site ]; then
  NURSITE=1; shift
  [ $# -ge 1 ] || { echo "--nur-site braucht --alle oder ein Template" >&2; exit 2; }
fi
if [ "$1" = --alle ]; then
  shift
  mapfile -t TEMPLATES < <(awk -F'\t+' '$1 !~ /^#/ && NF > 3 {gsub(/ /, "", $3); print $3}' "$ROOT/sites.nefall.sackgasse")
  ALLE=1
else
  TEMPLATES=("$1"); shift
  ALLE=0
fi
[ ${#TEMPLATES[@]} -gt 0 ] || { echo "Keine Templates gefunden" >&2; exit 1; }
if [ "$RELBRANCH" = sackgasse ] && [[ ! "$SBRANCH" > 24111216sackgasse ]]; then
  echo "SBRANCH=$SBRANCH sortiert nicht ueber 24111216sackgasse: Feldknoten wuerden ihn nicht nehmen" >&2; exit 1
fi
TARGETS=("$@")
if [ ${#TARGETS[@]} -eq 0 ]; then
  # ohne Angabe: die aktiven Targets aus targets.conf ("-" davor = aus)
  . "$ROOT/targets.conf"
  for t in "${GLUON_TARGETS[@]}"; do case "$t" in -*) ;; *) TARGETS+=("$t") ;; esac; done
fi
. "$ROOT/build.conf"
echo "== Sackgasse lokal: ${#TEMPLATES[@]} Template(s) (${TEMPLATES[*]}), ${TARGETS[*]}, Release $SBRANCH, Branch $RELBRANCH"

# 1. Gluon und Patch-Repos (nicht bei --nur-site, dort reicht Schritt 2)
if [ "$NURSITE" = 1 ]; then
  :
else
if [ ! -d "$ROOT/gluon/.git" ]; then
  git clone -q "$GLUON_REPO" "$ROOT/gluon"
fi
git -C "$ROOT/gluon" fetch -q origin
git -C "$ROOT/gluon" checkout -q -f "$GLUON_COMMIT"
git -C "$ROOT/gluon" clean -q -fd -e openwrt -e packages -e output -e tmp -e lede
PR="$ROOT/templates/${TEMPLATES[0]}/patchrepos"
. "$PR"
for r in $PATCHREPOS; do
  R=${r^^}; repo_var="PATCHREPO_${R}_REPO"; commit_var="PATCHREPO_${R}_COMMIT"
  d="$ROOT/patch-repos/$r"
  [ -d "$d/.git" ] || git clone -q "${!repo_var}" "$d"
  git -C "$d" fetch -q origin
  git -C "$d" checkout -q -f "${!commit_var}"
done
# Lokale Patch-Repos (patchrepos.local): draussen geholt, hier nur pruefen.
if [ -f "$ROOT/patchrepos.local" ]; then
  LOKAL="$(PATCHREPOS=""; . "$ROOT/patchrepos.local"; echo $PATCHREPOS)"
  . "$ROOT/patchrepos.local"
  for r in $LOKAL; do
    R=${r^^}; commit_var="PATCHREPO_${R}_COMMIT"
    d="$ROOT/patch-repos/$r"
    [ "$(git -C "$d" rev-parse HEAD 2>/dev/null)" = "${!commit_var}" ] \
      || { echo "patchrepos.local: $r steht nicht auf ${!commit_var}" >&2; exit 1; }
  done
fi
fi

# Nur ssh-rsa- und ssh-ed25519-Zeilen durchlassen. dropbear der Sackgasse ist
# seit gluon-patches-fixes d621e48 (security/dropbear-2020.81) 2020.81 mit
# ed25519, ohne ECDSA (04.12.2026); vorher kannte 2019.78 nur RSA.
nur_rsa_ed25519() {
  local l
  while IFS= read -r l; do
    case "$l" in
      *"'ssh-rsa "*|*"'ssh-ed25519 "*|*"''"*) printf '%s\n' "$l" ;;
      *ssh-*|*ecdsa-*) echo "WARNUNG: weder ssh-rsa noch ssh-ed25519, nicht eingebaut: ${l:0:40}..." >&2 ;;
      *) printf '%s\n' "$l" ;;
    esac
  done
}

# 2. Site zusammenbauen: site_bauen <template>
site_bauen() {
  local TEMPLATE="$1"
  SITEDIR="$ROOT/assembled/$TEMPLATE"
  IMAGEDIR="$ROOT/images/$SBRANCH/$TEMPLATE"
  LINE="$(awk -v t="$TEMPLATE" -F'\t+' '$1 !~ /^#/ && $3 ~ "^"t"[ ]*$" {print; exit}' "$ROOT/sites.nefall.sackgasse")"
  [ -n "$LINE" ] || { echo "Keine Zeile fuer $TEMPLATE in sites.nefall.sackgasse" >&2; return 1; }
  IFS=$'\t' read -r -a C <<< "$(echo "$LINE" | tr -s '\t ' '\t')"
  rm -rf "$SITEDIR"; mkdir -p "$(dirname "$SITEDIR")"
  cp -r -L "$ROOT/templates/$TEMPLATE" "$SITEDIR"
  rep() { find "$SITEDIR" -type f -print0 | xargs -0 sed -i "s;$1;$2;g"; }
  us() { echo "$1" | sed -e 's/_/ /g'; }
  SSHKEYS="$(nur_rsa_ed25519 < "$ROOT/buildkeys/${C[31]}")"
  if [ -n "${EXTRA_SSH_KEY:-}" ]; then
    local k n=0
    while IFS= read -r k; do
      case "$k" in
        'ssh-rsa '*|'ssh-ed25519 '*) SSHKEYS="$SSHKEYS
  	  '$k',"; n=$((n + 1)) ;;
        ''|'#'*) ;;
        *) echo "WARNUNG: Zeile in EXTRA_SSH_KEY ist weder ssh-rsa noch ssh-ed25519, nicht eingebaut" >&2 ;;
      esac
    done < "$EXTRA_SSH_KEY"
    [ "$n" -gt 0 ] || echo "WARNUNG: EXTRA_SSH_KEY enthaelt keinen brauchbaren Schluessel" >&2
  fi
  rep SBRANCH "$SBRANCH"; rep RELBRANCH "$RELBRANCH"; rep GLUONBRANCH "${C[1]}"
  rep SITECODE "${C[3]}"; rep DOMAINNR "${C[4]}"; rep SITESMALL "${C[5]}"; rep SITEBIG "${C[6]}"
  rep FFPREFIX "${C[7]}"; rep METAPREFIX "${C[8]}"; rep MESHSSID "${C[9]}"
  rep DOMAINNAME "$(us "${C[10]}")"; rep SUPERNODEDEFAULT "${C[11]}"; rep V4PREFIX "${C[12]}"
  rep V6PREFIX "${C[13]}"; rep WIFICH24 "${C[14]}"; rep WIFICH5 "${C[15]}"; rep MAPLAT "${C[16]}"
  rep MAPLON "${C[17]}"; rep MAPZOOM "${C[18]}"; rep DOMAINHASH "${C[19]}"
  rep METANAME "$(us "${C[20]}")"; rep METAWEBSITE "${C[21]}"; rep MAPWEBSITE "${C[22]}"
  rep FWWEBSITEHOST "${C[23]}"; rep FWWEBSITETLD "${C[24]}"; rep OPKGFQDN "${C[25]}"
  rep SUPERNODETLD "${C[26]}"; rep DOMAINREGIONDE "$(us "${C[27]}")"; rep DOMAINREGIONEN "$(us "${C[28]}")"
  rep SETUPSKIP "${C[29]}"
  rep KEYFILESIGN "$(sed ':a;N;$!ba;s/\n/\\n/g' "$ROOT/buildkeys/${C[30]}")"
  rep KEYFILESSH "$(printf '%s' "$SSHKEYS" | sed ':a;N;$!ba;s/\n/\\n/g')"
  rep DOMAINLONGNAME "$(us "${C[32]}")"
  if grep -rq "SITECODE\|KEYFILESSH\|SBRANCH" "$SITEDIR"/site.conf "$SITEDIR"/site.mk; then
    echo "Platzhalter nicht ersetzt:" >&2; grep -rn "SITECODE\|KEYFILESSH\|SBRANCH" "$SITEDIR"/site.* >&2; return 1
  fi
  lua5.1 -e "assert(loadstring('return ' .. io.open('$SITEDIR/site.conf'):read('*a')))" \
    || { echo "site.conf ist kein gueltiger Lua-Ausdruck" >&2; return 1; }
  ARGS=(GLUON_SITEDIR="$SITEDIR" GLUON_IMAGEDIR="$IMAGEDIR" GLUON_RELEASE="$SBRANCH"
        GLUON_AUTOUPDATER_BRANCH="$RELBRANCH" GLUON_AUTOUPDATER_ENABLED=1 BROKEN=1)
}

# Die fertige Site neben die Images legen, wie es das ParallelBuildsystem im
# 2025.1-Bau tut (Ausnahmen wie dort SITE_COPY_EXCLUDES). Ohne das gab es die
# site.conf eines Laufs nur in assembled/, und das ueberschreibt jeder Bau.
site_kopieren() {
  local ZIEL="$IMAGEDIR/site"
  rm -rf "$ZIEL"
  cp -a "$SITEDIR" "$ZIEL"
  find "$ZIEL" \( -name '*.old' -o -name '*.backup' -o -name '*~' -o -name '*.nonworking' \) -delete
}

if [ "$NURSITE" = 1 ]; then
  FEHLER=()
  for TEMPLATE in "${TEMPLATES[@]}"; do
    if [ ! -f "$ROOT/images/$SBRANCH/$TEMPLATE/sysupgrade/$RELBRANCH.manifest" ]; then
      echo "$TEMPLATE: kein images/$SBRANCH/$TEMPLATE/sysupgrade/$RELBRANCH.manifest, uebersprungen" >&2
      FEHLER+=("$TEMPLATE"); continue
    fi
    site_bauen "$TEMPLATE" || { FEHLER+=("$TEMPLATE"); continue; }
    site_kopieren
    echo "$TEMPLATE: site/ nachgetragen"
  done
  if [ ${#FEHLER[@]} -gt 0 ]; then
    echo "FEHLER: ${FEHLER[*]}" >&2; exit 1
  fi
  echo "== fertig: site/ in $ROOT/images/$SBRANCH (${#TEMPLATES[@]} Template(s))"
  exit 0
fi

site_bauen "${TEMPLATES[0]}"

cd "$ROOT/gluon"
# Module zuruecksetzen (wie GITRESET im ParallelBuildsystem): Aenderungen der
# post-update-Patches aus dem letzten Lauf wuerden make update sonst stoeren.
for m in openwrt packages/*; do
  [ -d "$m/.git" ] || continue
  git -C "$m" reset -q --hard
  git -C "$m" clean -q -fd
done

# 3. WR841 8M/16M (Gluon-Commit, legt patches/openwrt/0022-... an)
if ! grep -q "TL-WR841ND-N-Devices-for-8M-and-16M" <(ls patches/openwrt/); then
  git -c user.name=build -c user.email=build@localhost am -q "$ROOT/patches/0001-added-TP-Link-TL-WR841ND-N-Devices-for-8M-and-16M.patch"
fi

# 4. pre-update, make update
for r in $PATCHREPOS; do "$ROOT/patch-repos/$r/apply.sh" pre-update; done
make update "${ARGS[@]}"

# 5. alte Patches aus patches/ (erwarten cwd = gluon, patches unter ../patches)
for p in kernelswapon.sh ignore-preservechannels-for-outdoormode.sh; do
  echo "== patches/$p"; ( "$ROOT/patches/$p" )
done
for r in $PATCHREPOS; do "$ROOT/patch-repos/$r/apply.sh" post-update; done
if [ -n "${POST_HOOK:-}" ]; then
  echo "== POST_HOOK $POST_HOOK"; ( "$ROOT/$POST_HOOK" )
fi

# 6. bauen, je Template
FEHLER=()
SUMMARY="$ROOT/images/$SBRANCH/build-summary.txt"
mkdir -p "$ROOT/images/$SBRANCH"
for TEMPLATE in "${TEMPLATES[@]}"; do
  if ! site_bauen "$TEMPLATE"; then
    FEHLER+=("$TEMPLATE:site"); [ "$ALLE" = 1 ] && continue; exit 1
  fi
  ok=1
  for t in "${TARGETS[@]}"; do
    LOG="$ROOT/build-$SBRANCH-$TEMPLATE-$t.log"
    echo "== $TEMPLATE: make GLUON_TARGET=$t ($(date +%H:%M))"
    rc=0
    make GLUON_TARGET="$t" "${ARGS[@]}" -j "$JOBS" V=s > "$LOG" 2>&1 || rc=$?
    grep -E "^(ERROR|make\[[0-9]\]: \*\*\*)|too big" "$LOG" | tail -20 || true
    if [ "$rc" -ne 0 ]; then
      echo "Bau $TEMPLATE/$t gescheitert (rc=$rc), Log: $LOG" >&2
      FEHLER+=("$TEMPLATE:$t"); ok=0
      [ "$ALLE" = 1 ] && break; exit 1
    fi
  done
  [ "$ok" = 1 ] || continue
  make manifest "${ARGS[@]}"
  site_kopieren
  n=$(ls "$IMAGEDIR/sysupgrade" 2>/dev/null | grep -c -- '-sysupgrade\.\(bin\|img\.gz\)$' || true)
  echo "$TEMPLATE ok, $n sysupgrade-Images" | tee -a "$SUMMARY"
done
if [ ${#FEHLER[@]} -gt 0 ]; then
  echo "FEHLER: ${FEHLER[*]}" | tee -a "$SUMMARY" >&2
  exit 1
fi
echo "== fertig: $ROOT/images/$SBRANCH (${#TEMPLATES[@]} Template(s))"
