# Release Notes 26120519sta

**Neanderfunk-Firmware auf Basis von Gluon v2025.1.3**

Version `26120519sta`. Rund 800 Router laufen damit seit dem Abend des
08.12.2026. Zum Beitrag im Blog:
[Schneller online im Freifunk: Der Router vergibt die Adressen jetzt selbst](https://neanderfunk.de/schneller-online-im-freifunk-der-router-vergibt-die-adressen-jetzt-selbst/)

**Wo es die Firmware gibt:**

- **[Community-Downloader](https://routersoftware.neanderfunk.de/)**:
  Routermodell auswählen, Image herunterladen. Für viele Geräte mit
  Installationsanleitung.
- **[Firmware-Server](https://firmware.neanderfunk.de/firmware/)**: alle Images,
  auch frühere Versionen.

**Auto-Update:** Router mit eingeschaltetem Auto-Update holen sich diese
Version von selbst. Einstellungen, Knotenname und Ort bleiben erhalten.

Diese Release Notes beschreiben alles, was sich seit `26101610sta`
([Release Notes](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2025.1.3-5-g0ad3ad5_26101610sta),
[Blogbeitrag](https://neanderfunk.de/gluon-2025-1-3-neue-firmware-fuer-freifunk-router/))
geändert hat. Für `26112715sta` und die Testkandidaten dazwischen gab es kein
eigenes Release, ihre Änderungen stehen hier mit drin.

Rückmeldungen bitte an:

- Matrix: [#freifunk:neanderfunk.de](https://matrix.to/#/#freifunk:neanderfunk.de)
- E-Mail: [projekt@neanderfunk.de](mailto:projekt@neanderfunk.de)
- Mastodon: [@neanderfunk@nrw.social](https://nrw.social/@neanderfunk)
- Telegram: [Neanderfunk-Gruppe](https://t.me/+_rWKhNAJyvg5MWY0)

## Basis

| | |
|---|---|
| Gluon | [`ac283df`](https://github.com/freifunk-gluon/gluon/commit/ac283dfb5aa7a1c7a0874d8ee0df1917445c5c61) (Zweig v2025.1.x nach v2025.1.3), im Image `gluon-v2025.1.3-11-gac283df+` |
| OpenWrt | [`34fa4b1af5`](https://github.com/openwrt/openwrt/commit/34fa4b1af5a30d3a789f07078b91e23e78dad622) (openwrt-24.10 nach 24.10.8), Kernel 6.6.159 (vorher 6.6.151) |
| Site und Build | [FirmwareConfigs `0f70cc0`](https://github.com/Neanderfunk/FirmwareConfigs/tree/0f70cc0) |
| Paketfeed | [Neanderfunk/packages `1912df9`](https://github.com/Neanderfunk/packages/tree/1912df9) |
| Patches | [gluon-patches-packages `0a96b74`](https://github.com/Neanderfunk/gluon-patches-packages/tree/0a96b74), [gluon-patches-hardware `2262919`](https://github.com/Neanderfunk/gluon-patches-hardware/tree/2262919), [gluon-patches-fixes `7355966`](https://github.com/Neanderfunk/gluon-patches-fixes/tree/7355966) |

## Eine Firmware für alle Orte

- **Ein Image je Gerät.** Beim Herunterladen wählt man keinen Ort mehr. Den
  Ort sucht man im Einrichtungsassistenten aus; die Karte im Assistenten
  springt zum gewählten Ort, der bisherige Ort ist vorbelegt.
  Quelle: [config-mode](https://github.com/Neanderfunk/gluon-patches-packages/tree/0a96b74/config-mode)
- **Laufende Router behalten ihren Ort** beim Auto-Update von selbst, ebenso
  ihre WLAN-Kanäle.
  Quelle: [neanderfunk-domain-from-legacy](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-domain-from-legacy),
  [neanderfunk-preserve-wifichannel](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-preserve-wifichannel)
- **Ort wechseln** geht im Assistenten oder per SSH mit `domainswitch`. Die
  Statusseite und `nodestatus` zeigen den Namen des Orts mit seinem Kürzel und
  den letzten Ortswechsel.
  Quelle: [neanderfunk-banner](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-banner),
  [status-page](https://github.com/Neanderfunk/gluon-patches-packages/tree/0a96b74/status-page)
- **Vorgabe-Name** bei Neuinstallationen mit dem Kürzel des gewählten Orts.
  Trägt ein selbst vergebener Name das Kürzel des alten Orts, tauscht ein
  Ortswechsel das Kürzel mit.
  Quelle: [neanderfunk-default-hostname](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-default-hostname)
- **Domain-Helfer** (`neanderfunk-domainhelper`):
  - Verbindet ein Kabel Router zweier Orte, erkennt der Router das und trennt
    diese Verbindung, damit sich die beiden Netze nicht vermischen. Das gilt
    auch gegenüber älterer Firmware mit erkennbarem Ort, Router der
    Sackgasse zählen zu ihrem Ort. Wechselt der Nachbar in den eigenen Ort,
    verbindet der Router wieder. Nachbar-Communities lösen nichts aus.
  - Hängt ein Router per Kabel an einem anderen Ort und hat selbst keinen
    Uplink, folgt er nach einer Stunde diesem Ort.
  - Eine Gruppe Router ohne Weg ins Internet sucht per WLAN nach Nachbarn und
    kommt über einen Kanal- oder Ortswechsel wieder ans Netz.
  Die WLAN-Suche dafür läuft passiv, das Freifunk-WLAN bleibt dabei an.
  Quelle: [neanderfunk-domainhelper](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-domainhelper)

## Adressen vom eigenen Router

- **Der Router vergibt die IPv4-Adressen selbst** (ddhcpd), ohne den Weg über
  das VPN. Die Router eines Orts teilen sich den Adressbereich untereinander
  auf. Namen beantwortet der Router zuerst aus seinem Zwischenspeicher,
  unbekannte fragt er bei den Supernodes nach. Ziel: Handys sollen seltener
  „Kein Internet“ melden.
  Quelle: [neanderfunk-ddhcpd](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-ddhcpd),
  [Neanderfunk/ddhcpd](https://github.com/Neanderfunk/ddhcpd)
- Die Statusseite zeigt einen Block „DHCP (ddhcpd)“, `nodestatus` eine Zeile
  dazu.
- **Eigenes IPv4-Netz je Ort:** `10.NN.0.0/16`, `NN` ist die Nummer des Orts
  ohne führende Null. Die eigene Statusseite erreicht man unter `10.NN.0.1`,
  Name (`nextnode`, `nn`) und IPv6-Adresse bleiben.
- **Keine externen DNS-Server mehr:** Unbekannte Namen fragt der Router nur
  noch bei den Supernodes nach (`::ac1`).

## Sicherheit

- **CVE-2026-139281** (Linux, IPv6-conntrack) geschlossen.
  Quelle: [security/kernel-ipv6-conntrack-nhoff](https://github.com/Neanderfunk/gluon-patches-fixes/tree/7355966/security),
  [Linux `48d522b65fb0`](https://git.kernel.org/linus/48d522b65fb0)
- **Kernel 6.6.159** statt 6.6.151 und 55 weitere Commits aus openwrt-24.10.
  Quelle: [Vergleich](https://github.com/openwrt/openwrt/compare/a1ea57bd05...34fa4b1af5)

## Gluon

- **Gluon v2025.1.x:** Speicher-Einstellungen für 64-MB-Geräte greifen
  wieder ([#3855](https://github.com/freifunk-gluon/gluon/pull/3855)),
  das dnsmasq am WAN reagiert per procd auf Änderungen der `resolv.conf`
  ([#3863](https://github.com/freifunk-gluon/gluon/pull/3863)).

## WLAN und Treiber

- **mac80211 (Mesh):** Fällt ein Mesh-Nachbar weg, baut der Router dessen
  Block-Ack-Sitzungen ab. Vorher konnte der Unicast zu einem neu gestarteten
  Nachbarn hängen bleiben.
  Quelle: [gluon-patches-hardware `b705e0c`](https://github.com/Neanderfunk/gluon-patches-hardware/commit/b705e0c)
- **ath11k:** keine A-MSDUs auf Mesh-Interfaces (Test), REO-Queue beim Ende
  der RX-Aggregation zurückgesetzt.
  Quelle: [gluon-patches-hardware `2262919`](https://github.com/Neanderfunk/gluon-patches-hardware/commit/2262919),
  [`3e10f7d`](https://github.com/Neanderfunk/gluon-patches-hardware/commit/3e10f7d)

## Selbstprüfung und Supernodes

- **linkcheck 3:** findet Mesh-Nachbarn, deren Verbindung besteht, über die
  aber kein Unicast mehr ankommt, und löscht deren Eintrag einzeln. Der
  Anycast-Check prüft zusätzlich `::ac1` im ULA-Netz des Orts; fällt das
  öffentliche IPv6-Prefix weg, startet der Router deshalb nicht mehr neu.
  Quelle: [neanderfunk-linkcheck](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-linkcheck)
- **Reserve-Supernodes** `carme` und `ananke` stehen zusätzlich in der
  Firmware. So können Supernodes dazukommen, ohne dass die Firmware neu gebaut
  werden muss.
- **respondd** antwortet wieder auf Gluons Standard-Multicastgruppen
  (`ff02::2:1001`, `ff05::2:1001`).

## Einrichtung und Bedienung

- Assistent: Hinweis mit Erklärung bei „Automatische Updates“, Passwortfeld
  lässt sich wieder leeren, die rote Fehlerzeile verschwindet, sobald das Feld
  wieder gültig ist, Neustart-Seite nach einem Upgrade mit Link und
  automatischem Neuladen.
- Der Hotfix für ein fehlendes IPv6-Präfix am Client-Netz lief im neuen Image
  nie; jetzt läuft er und meldet den Fehler einmal je Start.
- Seite „Netzwerk“: genau eine Rolle je Anschluss, als Auswahlknöpfe.
- Hat der Router keinen Uplink, schlägt die Begrüßung per SSH `vpn off` vor.
  Quelle: [neanderfunk-config-mode-theme](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-config-mode-theme),
  [neanderfunk-port-roles](https://github.com/Neanderfunk/packages/tree/1912df9/neanderfunk-port-roles)

## Neue Geräte

- Mercusys MR80X v2 und MR3000X v2.0 (qualcommax-ipq50xx).
- GL.iNet GL-AX1800 und GL-AXT1800 (qualcommax-ipq60xx).
- TP-Link EAP683-LR und EAP683-UR, Zyxel WX5600-T0 (Backports aus OpenWrt main).
- 28 Geräte mit MT7986 aus OpenWrt 24.10, darunter Bananapi BPI-R3, ASUS TUF
  AX4200Q, TP-Link Archer AX80 v1 und Xiaomi Redmi Router AX6000.
- Targets `kirkwood-generic` (Linksys E4200 v2, EA4500) und
  `lantiq-xrx200_legacy`.
- Factory-Images für GL.iNet GL-E750, GL-XE300 und Netgear WNDR3700 v5.
  Quelle: [gluon-patches-hardware](https://github.com/Neanderfunk/gluon-patches-hardware/tree/2262919)

## Schlüssel

- SSH-Schlüssel auf ed25519 umgestellt: `adorfer`, `alex`, `mhl`,
  `pharmajoe`, `wrench`.
- Signierer `mhl` und `wrench` neu, neuer Signierschlüssel `Neanderfunk`; der
  Zweig `stable` verlangt jetzt 4 Signaturen.
  Quelle: [FirmwareConfigs buildkeys](https://github.com/Neanderfunk/FirmwareConfigs/tree/0f70cc0/buildkeys)

## Bekannte Einschränkungen

- ddhcpd vergibt nach dem Start eines Routers 30 Sekunden lang keine Adressen
  (Lernphase), in der Zeit antworten die Supernodes. Sind Teile des Netzes
  getrennt, können Adressen doppelt vergeben werden; das löst sich nach dem
  Zusammenwachsen spätestens nach einer Lease-Zeit (5 Minuten).

- Geräte mit 4 MB Flash und 32 MB RAM bleiben in der Sackgasse 2021.1 und
  bekommen kein ddhcpd; ihre Adressen kommen weiter von den Supernodes.
- Nicht automatisch: Xiaomi Redmi AX6S und Linksys E8450 (UBI) stehen nicht im
  Manifest.
- Der ath11k-Patch gegen A-MSDUs im Mesh ist als Test markiert und kann
  zurückgenommen werden.
