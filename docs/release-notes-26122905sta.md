# Release Notes 26122905sta

**Neanderfunk-Firmware auf Basis von Gluon v2026.1**

Version `26122905sta`. Unsere erste stabile Version auf Gluon 2026.1, mit
OpenWrt 25.12 und Linux 6.12.

**Wo es die Firmware gibt:**

- **[Community-Downloader](https://routersoftware.neanderfunk.de/)**:
  Routermodell auswählen, Image herunterladen. Für viele Geräte mit
  Installationsanleitung.
- **[Firmware-Server](https://firmware.neanderfunk.de/firmware/)**: alle Images,
  auch frühere Versionen.
- **[Geräteliste](https://github.com/Neanderfunk/FirmwareConfigs/blob/v2026.1.x/docs/geraete-26122905sta.md)**:
  alle Modelle, für die es diese Version gibt, nach Hersteller sortiert.

**Auto-Update:** Diese Version ist zunächst für neue Router und zum
Aktualisieren von Hand. Router im Netz bekommen sie noch nicht automatisch, das
folgt später.

Diese Release Notes beschreiben, was sich seit `26122313sta`
([Release Notes](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2025.1.3-11-gac283df_26122313sta))
geändert hat.

Rückmeldungen bitte an:

- Matrix: [#freifunk:neanderfunk.de](https://matrix.to/#/#freifunk:neanderfunk.de)
- E-Mail: [projekt@neanderfunk.de](mailto:projekt@neanderfunk.de)
- Mastodon: [@neanderfunk@nrw.social](https://nrw.social/@neanderfunk)
- Telegram: [Neanderfunk-Gruppe](https://t.me/+_rWKhNAJyvg5MWY0)

## Basis

| | |
|---|---|
| Gluon | [`bdba980`](https://github.com/freifunk-gluon/gluon/commit/bdba980ae21aa6ab3bec7c4d56fedf8727601cf5) (Branch v2026.1.x nach v2026.1), im Image `gluon-v2026.1-8-gbdba980+` |
| OpenWrt | [`28b2ec11`](https://github.com/openwrt/openwrt/commit/28b2ec11) (openwrt-25.12, 25.12.7), Kernel 6.12.122 |
| WLAN und Mesh | mac80211 6.18.67, batman-adv 2025.4 |
| Site und Build | [FirmwareConfigs `30a8b0d6`](https://github.com/Neanderfunk/FirmwareConfigs/tree/30a8b0d6) |
| Paketfeed | [Neanderfunk/packages `855d0e68`](https://github.com/Neanderfunk/packages/tree/855d0e68) |
| Patches | [gluon-patches-packages `e2c79045`](https://github.com/Neanderfunk/gluon-patches-packages/tree/e2c79045), [gluon-patches-hardware `40d61706`](https://github.com/Neanderfunk/gluon-patches-hardware/tree/40d61706), [gluon-patches-fixes `c7a98cb6`](https://github.com/Neanderfunk/gluon-patches-fixes/tree/c7a98cb6) |

## Kurz für Nutzende

- **Neue Basis:** OpenWrt 25.12 mit Linux 6.12, der Unterbau ist damit
  aktuell.
- **Kein Rogue DHCP-Server mehr:** Hängt ein Router im Setup-Mode versehentlich
  am Heimnetz, verteilt er dort keine Adressen, sondern holt sich selbst eine.
- **Neue Modelle**, die Liste steht unten.
- **Mehr freier Arbeitsspeicher:** auf fünf verglichenen Modellen 8 bis 16 MB
  mehr.

## Vor dem Update lesen

- **Feste Adresse im Heimrouter:** Der Freifunk-Router meldet sich am WAN mit
  einer anderen DHCP-Kennung (IPv4 und IPv6). Wer ihm im Heimrouter eine feste
  Adresse gegeben hat, muss sie neu zuordnen.
- **Update nur ab v2023.2:** Wer eine ältere Version ab v2022.1 hat, installiert
  erst die [2025.1 vom Firmware-Server](https://firmware.neanderfunk.de/firmware/stable.2025.1.3-26122313sta/ffnef-multi/sysupgrade/).
  Ist die Version noch älter, installiere den Router neu.
- **Router von einer anderen Community:** Übernimm die alten Einstellungen
  nicht, sondern installiere neu (`sysupgrade -n`).
- **apk statt opkg:** Der Paketmanager heißt jetzt `apk`. Selbst installierte
  Pakete sind nach dem Update weg, wie bisher.
- **x86:** Netzwerkkarten heißen jetzt `enpXsY` oder `enxXXXXXX`. Die Rollen der
  Ports bleiben erhalten.

## Neue Modelle

- ASUS Lyra Mini (MAP-AC1300)
- Cudy M3000 v2 (gemeinsames Image mit v1)
- Linksys MX4200 v1 und MX5500, Velop VLP01 (baugleich mit WHW01)
- NETGEAR Orbi RBR20, RBS20, RBR40 v1 und RBS40 v1
- NETGEAR WAX610
- NETGEAR WAX610Y (eingeschränkt)
- Plasma Cloud PAX1800-Lite
- TP-Link Deco M5 v3
- TP-Link Festa F52-Outdoor v1
- TP-Link Festa FR365 v1 (eingeschränkt)

Was "eingeschränkt" heißt, steht oben in der
[Geräteliste](https://github.com/Neanderfunk/FirmwareConfigs/blob/v2026.1.x/docs/geraete-26122905sta.md).

Diese neuen Modelle hatten wir nicht selbst in der Hand. Rückmeldungen helfen uns.

Der Zyxel NWA55AXE läuft jetzt ohne Einschränkung, den Setup-Mode erreicht man
dort über das Netz.

## Setup-Mode

- **Am Heimrouter:** Findet der Router am LAN-Port einen anderen DHCP-Server,
  verteilt er keine Adressen, sondern holt sich dort eine. Im Heimrouter steht
  er als `gluon-setup-XXXX` (die letzten vier Stellen seiner MAC-Adresse). Öffne
  im Browser die IP-Adresse, die dort steht, mit `http://` davor.
- **Kein SSH am Heimrouter:** Dort ist im Setup-Mode nur die Einrichtungsseite
  offen. Steckt das Kabel direkt am Rechner, geht auch SSH.
- **Im Freifunk-Netz** selbst ist die Einrichtungsseite nicht erreichbar. Steck
  den neuen Router an den Heimrouter oder direkt an den Rechner.
- **Nach dem Einrichten** kommt das Kabel vom Heimrouter an den WAN-Port. Nur
  Geräte mit einem einzigen Port bleiben so gesteckt.
- **Ohne Eingabe** startet er am Heimrouter nach 20 Minuten neu, sonst wie bisher
  nach 24 Stunden.
- **Direkt am Rechner** geht es wie gewohnt: `http://192.168.1.1` (nicht https),
  nach rund 15 Sekunden.
- **Mehrere neue Router am selben Switch:** Einer hat die 192.168.1.1. Ist er
  eingerichtet, übernimmt nach etwa einer Minute der nächste. Welcher gerade
  antwortet, zeigt der Name auf der Seite. Das klappt nur, wenn alle schon diese
  Firmware haben.

## Speicher und Geräte

- **Mehr freier Arbeitsspeicher**, je eine Messung gegen `26122313sta`, bei
  unterschiedlicher Laufzeit. Geräte mit 64 MB RAM haben wir dafür nicht
  verglichen:

  | Modell | vorher | jetzt |
  |---|---|---|
  | Xiaomi Mi Router 4A Gigabit | 21 MB | 37 MB |
  | Mercusys MR80X v2 | 52 MB | 61 MB |
  | Extreme Networks AP3825i | 139 MB | 149 MB |
  | Zyxel NWA55AXE | 148 MB | 160 MB |
  | D-Link M60 | 365 MB | 373 MB |

- **FRITZ!Box 4040 und andere mit ipq40xx:** Bleibt Ethernet nach dem Start tot,
  startet der Router einmal von selbst neu.
- **D-Link AQUILA PRO AI M30 und M60 aus Doppel- und Dreierpacks:** In den
  Release Notes von Gluon steht, dass solche Geräte dieselbe MAC-Adresse
  bekommen und sich gegenseitig stören können. Mit unserer Firmware passiert das
  nicht, das ist schon in unserer 2025.1 behoben.

## Bekannte Einschränkungen

- Auf Ubiquiti UniFi AP, Rocket M XM und NanoStation M XW und auf Geräten mit
  sehr wenig Flash (etwa TP-Link Archer C6 v2) gibt es kein `apk`, dort lassen
  sich keine Pakete nachinstallieren.
- Auf Modellen mit 64 MB RAM und zwei WLAN-Modulen (etwa Netgear R6120) kann
  `apk` kein https. `apk update` meldet dort Fehler für einige Quellen, die
  Pakete von unserem Server gehen trotzdem.
- TP-Link Archer C6 v2 und TL-WR902AC v1: Es gibt kein Factory-Image mehr. Für
  die Erstinstallation nimmst du das Factory-Image der Version `26122313sta` und
  aktualisierst danach, die Anleitung im Downloader führt durch beide Schritte.
  Wer schon Freifunk-Firmware darauf hat, kann wie gewohnt aktualisieren.
- Linksys E8450 (UBI) bekommt weiter keine automatischen Updates.
- Extreme Networks AP3825i: Nach dem Update kann der erste Start bis zu
  10 Minuten dauern. Bitte solange nicht den Strom ziehen.
