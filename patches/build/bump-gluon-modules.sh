#!/bin/bash
#
# Hebt die Modul-Pins von Gluon v2026.1 (OpenWrt, Feeds gluon und packages)
# auf den Stand von Gluon main ee18aeb7. Begruendung und Ende im Patch.
#
# Laeuft in der Phase pre-update und dort zuerst: "make update" liest modules,
# und die Patch-Repos pruefen den Stand.
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie prepare.sh es tut:
#   pushd ../gluon ; ../patches/build/bump-gluon-modules.sh ; popd

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

echo "Gluon-Module auf OpenWrt v25.12.7"

apply_patch "$PATCH_DIR/gluon-modules-bump.patch" \
  "modules" \
  'OPENWRT_COMMIT=28b2ec11ef18b9db015c31c58c1f1b9693b3ed73'
