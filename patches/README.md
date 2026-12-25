# patches/ – Neanderfunk-eigene Änderungen an Gluon

*Patches für Gluon v2026.1.x, die nur Freifunk im Neanderland braucht. Was
auch anderen nützt, liegt in eigenen Repos, siehe unten.*

## Wo die Patches liegen

Seit 27.09.2026 sind die Patches nach Nutzen für Dritte getrennt:

| Repo | Inhalt |
| --- | --- |
| [Neanderfunk/gluon-patches-hardware](https://github.com/Neanderfunk/gluon-patches-hardware) | zusätzliche Geräte und Targets, Geräte-Korrekturen, Treiber, primäre MACs |
| [Neanderfunk/gluon-patches-fixes](https://github.com/Neanderfunk/gluon-patches-fixes) | lowmem, allgemeine Fehlerbehebungen, Config-Mode-Wizard, Outdoor-Schalter, Paketpatches für Airtime und ffac |
| [Neanderfunk/gluon-patches-packages](https://github.com/Neanderfunk/gluon-patches-packages) | Statusseite und Setup-Mode-Netz; nur mit den Paketen aus [Neanderfunk/packages](https://github.com/Neanderfunk/packages) sinnvoll |
| dieses Verzeichnis | was nur für Neanderfunk Sinn ergibt |

Welche Stände gebaut werden, steht in der Pin-Datei
`templates/common/patchrepos` (REPO, BRANCH und COMMIT je Repo, wie Gluons
`modules`). `templates/common/prepare.sh` holt die Repos in pre-update am
gepinnten Commit nach `patch-repos/<name>` neben dem Gluon-Baum und ruft in
beiden Phasen erst deren `apply.sh` auf, dann die Skripte hier:

- **pre-update**, vor Gluons `make update`: legt Dateien ab, die
  `make update` auf die Module anwendet.
- **post-update**, danach.

Die Reihenfolge steht nur in `prepare.sh`.

## Inhalt

| Skript | Phase | Zweck |
| --- | --- | --- |
| `build/bump-gluon-modules.sh` | pre-update | Modul-Pins von Gluon v2026.1 auf den Stand von main (OpenWrt v25.12.7); entfällt mit dem nächsten Stand von v2026.1.x |
| `build/patch-gluon-makefiles.sh` | post-update | Gluon-Makefile: `GLUON_TARGETS` per override und `.config` bei gleichem Inhalt mit alter mtime; `scripts/clean_output.lua` behält die Paketausgabe bei weiteren Sites; OpenWrt `include/image.mk` baut Initramfs-Kernel nur für Geräte, deren Images ihn brauchen |

## Abhängigkeiten

* pre-update-Skripte wirken nur, wenn danach `make update` läuft.
