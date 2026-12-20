# FirmwareConfigs, Branch v2021.x: die Sackgasse

Konfiguration der **Sackgasse** von Freifunk im Neanderland (Neanderfunk): eine
Firmware auf Gluon v2021.1.x (OpenWrt 19.07, Kernel 4.14) für Geräte mit 4 MB
Flash und 32 MB RAM, die Gluon nach 2021.1 nicht mehr unterstützt. Die Knoten
bleiben auf dieser Linie stehen und bekommen von hier ihre Updates über den
Autoupdater-Branch `sackgasse`. Alle anderen Geräte laufen auf der
Multidomain-Firmware im Branch `v2025.1.x` dieses Repos.

Gluon v2021.1.x und openwrt-19.07 bekommen upstream nichts mehr. Was die
Sackgasse über den Gluon-Stand hinaus mitbringt, sind eigene Backports, vor
allem in den Patch-Repos:

- [Neanderfunk/gluon-patches-fixes](https://github.com/Neanderfunk/gluon-patches-fixes/tree/v2021.1.x),
  Branch `v2021.1.x`: Sicherheits-Backports (batman-adv 2024.3, dropbear
  2020.81, Userspace, Kernel), Flash sparen auf ar71xx-tiny, Config-Mode-Wizard,
  WLAN-Puffer, tunneldigger.
- [Neanderfunk/gluon-patches-hardware](https://github.com/Neanderfunk/gluon-patches-hardware/tree/v2021.1.x),
  Branch `v2021.1.x`: ag71xx, ath9k, Kernel- und mac80211-Backports.
- [Neanderfunk/gluon-patches-packages](https://github.com/Neanderfunk/gluon-patches-packages/tree/v2021.1.x),
  Branch `v2021.1.x`: Statusseite und Setup-Mode, passend zu den Paketen aus
  [Neanderfunk/packages](https://github.com/Neanderfunk/packages/tree/v2021.1.x).

Bis 2021 war dieser Branch identisch mit `eulenfunk/firmware` v2021.x; der Stand
von damals liegt im Tag `archiv/v2021.x-eulenfunk-b642e73`.

## Aufbau

| Datei | sagt |
|---|---|
| `build.conf` | Gluon-Pin (`GLUON_COMMIT`) |
| `targets.conf` | welche Targets gebaut werden (ar71xx-tiny, ar71xx-generic) |
| `sites.nefall.sackgasse` | eine Zeile je Domain und Variante; auskommentierte Zeilen baut niemand |
| `templates/05_mon/` | die einzige echte Vorlage (site.conf, site.mk, modules, patchrepos, i18n/); alle übrigen Templates sind Symlinks darauf |
| `templates/05_mon/modules` | Feed-Pin `PACKAGES_NEANDERFUNK_COMMIT` |
| `templates/05_mon/patchrepos` | Pins der drei Patch-Repos |
| `patches/` | was nur hier gebraucht wird: `0001` (TL-WR841N/ND mit 8 und 16 MB), `kernelswapon*`, `ignore-preservechannels-for-outdoormode*` |
| `buildkeys/` | Signatur- und SSH-Schlüssel; `untrustworthy-buildbot-signkey.*` ist absichtlich öffentlich |
| `scripts/build-local.sh` | der Bau, im Docker-Container |
| `scripts/buildbot-signieren.sh` | Buildbot-Signatur in die Manifeste eines Laufs |
| `docs/` | Bauanleitung, Release Notes, Sammelliste für die nächsten |

Jede Domain gibt es zweimal: normal und als `-key` mit den SSH-Schlüsseln der
Admins und ohne Config-Mode. Die `-key`-Firmware ist nur für Administratoren,
nicht ohne Rücksprache verwenden.

## Bauen

Siehe `docs/bauen.md`. Kurz: OpenWrt 19.07 baut nicht mit aktuellen
Host-Compilern, deshalb läuft der Bau in einem Container mit Ubuntu 20.04
(`scripts/docker/`), aufgerufen über `scripts/build-local.sh`.

## Signaturen

Der Buildbot signiert die Manifeste mit einem Schlüssel, der öffentlich ist.
Das sichert nur den Download-Weg ab, nicht die Integrität der Firmware. Die
Branches `sackgasse` und `broken` verlangen je 4 gültige Signaturen
(`good_signatures` in `templates/05_mon/site.conf`), also drei von
Maintainern neben der des Buildbots.
