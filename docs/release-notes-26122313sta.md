# Release Notes 26122313sta

**Neanderfunk-Firmware auf Basis von Gluon v2025.1.3**

Version `26122313sta`. Gluon, OpenWrt und Kernel sind dieselben wie bei
`26121002sta`. Neu sind Sicherheitsfixe für DNS und WLAN, ein zuverlässigeres
Verhalten bei Updates und im Mesh, und 15 weitere Modelle bekommen
automatische Updates.

**Wo es die Firmware gibt:**

- **[Community-Downloader](https://routersoftware.neanderfunk.de/)**:
  Routermodell auswählen, Image herunterladen. Für viele Geräte mit
  Installationsanleitung.
- **[Firmware-Server](https://firmware.neanderfunk.de/firmware/)**: alle Images,
  auch frühere Versionen.
- **[Geräteliste](https://github.com/Neanderfunk/FirmwareConfigs/blob/v2025.1.x/docs/geraete-26122313sta.md)**:
  alle Modelle, für die es diese Version gibt, nach Hersteller sortiert.

**Auto-Update:** Router mit eingeschaltetem Auto-Update holen sich diese
Version von selbst. Einstellungen, Knotenname und Ort bleiben erhalten.
Verteilt wird sie seit dem 24.12.2026.

Diese Release Notes beschreiben, was sich seit `26121002sta`
([Release Notes](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2025.1.3-11-gac283df_26121002sta))
geändert hat.

Die Zusammenfassung ohne Technikdetails steht im
[Blogbeitrag](https://neanderfunk.de/firmware-update-zu-weihnachten-sicherheitsfixes-und-weniger-neustarts/).

Rückmeldungen bitte an:

- Matrix: [#freifunk:neanderfunk.de](https://matrix.to/#/#freifunk:neanderfunk.de)
- E-Mail: [projekt@neanderfunk.de](mailto:projekt@neanderfunk.de)
- Mastodon: [@neanderfunk@nrw.social](https://nrw.social/@neanderfunk)
- Telegram: [Neanderfunk-Gruppe](https://t.me/+_rWKhNAJyvg5MWY0)

## Basis

| | |
|---|---|
| Gluon | [`ac283df`](https://github.com/freifunk-gluon/gluon/commit/ac283dfb5aa7a1c7a0874d8ee0df1917445c5c61) (Zweig v2025.1.x nach v2025.1.3), im Image `gluon-v2025.1.3-11-gac283df+`, unverändert |
| OpenWrt | [`34fa4b1af5`](https://github.com/openwrt/openwrt/commit/34fa4b1af5a30d3a789f07078b91e23e78dad622) (openwrt-24.10 nach 24.10.8), Kernel 6.6.159, unverändert |
| Site und Build | [FirmwareConfigs `98c3dcb`](https://github.com/Neanderfunk/FirmwareConfigs/tree/98c3dcb) (vorher `e23b1fb`) |
| Paketfeed | [Neanderfunk/packages `fc9ae40`](https://github.com/Neanderfunk/packages/tree/fc9ae40) (vorher `d34eed8`) |
| Patches | [gluon-patches-packages `93dc024`](https://github.com/Neanderfunk/gluon-patches-packages/tree/93dc024) (vorher `0a96b74`), [gluon-patches-hardware `7658720`](https://github.com/Neanderfunk/gluon-patches-hardware/tree/7658720) (vorher `2262919`), [gluon-patches-fixes `079bf59`](https://github.com/Neanderfunk/gluon-patches-fixes/tree/079bf59) (vorher `7355966`) |

## Kurz für Nutzende

- **Sicherheitsfixe** für den DNS-Cache, den jeder Router für die Geräte im
  Freifunk-WLAN betreibt, und für WLAN-Treiber.
- **Weniger Neustarts:** Wer sein Freifunk-WLAN nachts oder per Taster
  abschaltet, löst damit keinen Neustart mehr aus.
- **Abgebrochene Updates** (im ungünstigen Moment abbrechende) lassen den Router nicht mehr ohne Netz zurück.
- **Automatische Updates** für 15 weitere Modelle, die Liste steht unten.
- **Mesh per Kabel:** Router pendeln nicht mehr zwischen zwei Orten, die am
  selben Kabel hängen.

## Sicherheit

- **DNS (dnsmasq):** 36 Sicherheitsfixe, die in OpenWrt 24.10 noch fehlen,
  darunter CVE-2026-149676 (CVSS 9.2) und CVE-2026-133730. Ein Teil betrifft
  Funktionen, die bei uns deaktiviert sind (etwa DNSSEC).
  Quelle: [security/dnsmasq-fixes](https://github.com/Neanderfunk/gluon-patches-fixes/tree/079bf59/security)
- **WLAN (mt76):** Fünf Fixe prüfen fehlerhafte WLAN-Frames, bevor sie den
  Router zum Absturz bringen (mt7915/MT7981/MT7986, mt7615, mt7603, mt76x02).
  Keine CVE.
  Quelle: [security/mt76-rx-fixes](https://github.com/Neanderfunk/gluon-patches-fixes/tree/079bf59/security)
- **Autoupdater:** Überlange oder endlose Antworten eines Update-Servers
  bricht der Router sofort ab, statt bis zum Timeout zu warten. Kommt etwas
  anderes als ein Manifest, steht das jetzt so im Log.
- **Domain-Helfer:** Angaben von Nachbarknoten werden strenger geprüft.

## WLAN und Treiber

- **mt7915/MT7981/MT7986 und mt7615/MT7663:** Meldet sich ein Gerät im
  falschen Moment vom WLAN ab, stürzt der Router nicht mehr ab.
- **MT7663** (u.a. Archer C50 v6, WR902AC v4): Broadcast- und
  Multicast-Verkehr bleibt nicht mehr hängen, wenn sich das letzte Gerät im
  Stromsparmodus abmeldet.
- **mt76x02:** Im privaten WLAN geht der erste Frame nach dem Verbinden nicht
  mehr verloren.
- **WLAN-Mesh (mac80211):** Kommt ein Nachbar mit anderer Kanalbreite oder
  anderen HT-Einstellungen wieder, erfahren ath10k, ath11k und mt7915 davon und
  wählen passende Datenraten. Backport eines offenen Patches von maurerle.
  Quelle: [kernel/mac80211-mesh-peer-capa](https://github.com/Neanderfunk/gluon-patches-hardware/tree/7658720/kernel)
- **MikroTik wAP G-5HacT2HnD:** ath10k statt ath10k-ct, für das Mesh auf 5 GHz.
  **MikroTik wAP ac:** speichersparende ath10k-Variante.

## Automatische Updates für weitere Modelle

Diese Geräte fanden bisher kein Update, weil ihr Name im Manifest nicht
passte. Wer dort schon 2025.1 installiert hat, bekommt Updates ab jetzt
automatisch:

- Adtran SDG-8612, SDG-8614, SDG-8622 und SDG-8632
- GL.iNet GL-MT2500 (Variante mit MaxLinear-PHY)
- MikroTik mAP lite (mAPL-2nD) und wAP R (wAPR-2nD)
- TP-Link Archer AX80 v1
- Wavlink WL-WN536AX6 Rev a
- Xiaomi Mi AC1200 Range Extender (RA75)
- Xiaomi Redmi AX6000 (Stock-Layout)
- Zyxel EX5601-T0 (Stock-Layout und ubootmod) und WX5600-T0 (ubootmod)

Wieder dabei ist außerdem der Xiaomi Redmi AX6S mit dem neuen Flash-Layout,
also mit 2025.1 über das Factory-Image installiert.

Quelle: [gluon-patches-hardware](https://github.com/Neanderfunk/gluon-patches-hardware/tree/7658720)

## Updates und Eigendiagnose

- **Abgebrochenes Update:** Bricht ein Update nach dem Start von sysupgrade ab,
  laufen Netz und Dienste von selbst wieder an. Bisher blieb der Router bis
  zum manuellen Neustart ohne Netz.
- **WLAN abgeschaltet:** Schaltet der Zeitplan (ap-timer) oder der WLAN-Taster
  das Freifunk-WLAN ab, folgt nicht mehr nach rund 15 Minuten ein Neustart.
  Der Zeitplan greift erst, wenn die Uhr per ntp gestellt ist.
- **Voller Arbeitsspeicher:** Der Router startet neu, wenn `/tmp` zweimal
  hintereinander (alle 7 Minuten) zu mindestens 80 % voll ist, aber nicht
  während eines Updates. Abschaltbar über `hotfix.tmp_full`.
- **Neustart bei Speichermangel** klappt auch dann, wenn sich kein Prozess mehr
  starten lässt.
- **Wöchentlicher Neustart:** kein unnötiger Neustart mehr, wenn die Uhrzeit
  erst während der Wartezeit kommt.
- **linkcheck:** Ein hängendes `iw` legt die Prüfung nicht mehr dauerhaft lahm.
  Quelle: [neanderfunk-hotfix](https://github.com/Neanderfunk/packages/tree/fc9ae40/neanderfunk-hotfix),
  [neanderfunk-linkcheck](https://github.com/Neanderfunk/packages/tree/fc9ae40/neanderfunk-linkcheck)

## Mesh und Netz

- **Domain-Helfer 0.18:** Router pendeln nicht mehr zwischen zwei Orten, die am
  selben Kabel hängen. Getrennt wird nur noch der betroffene Port statt der
  ganzen Mesh-Bridge, bei mehreren Verbindungen jede für sich. Der letzte
  Ortswechsel nennt jetzt auch die Schnittstelle.
  Quelle: [neanderfunk-domainhelper](https://github.com/Neanderfunk/packages/tree/fc9ae40/neanderfunk-domainhelper)
- **Mesh am LAN:** Auf Geräten mit mehreren einzelnen LAN-Ports und eigener
  LAN-MAC (gefunden am Mercusys MR80X v2) fallen die LAN-Ports beim Neuladen
  des Netzwerks nicht mehr kurz aus dem Mesh.
- **ddhcpd** (IPv4-Adressen für Clients) startet nach `gluon-reload` wieder mit.
  Bisher lief er danach ohne Verbindung zu den anderen Routern weiter.
- **Bandbreitenbegrenzung des Mesh-VPN:** Wer sie eingeschaltet hat, bekommt
  jetzt die eingestellte Rate. Bisher blieb davon rund ein Viertel übrig
  (Backport aus Gluon main).
- **respondd:** Der Cache für Abfragen greift wieder. Karte, Statusseite und
  Nachbarknoten machen dem Router damit weniger Arbeit.
- **Statusseite:** Der Zwischenspeicher für Gateway-Namen ist begrenzt.

## Einrichtung und Bedienung

- **Setup-Seite:** Privates WLAN und Freifunk-/Mesh-WLAN lassen sich in einem
  Speichervorgang ändern, ohne dass eine der Änderungen verloren geht. Neue
  Begrüßung.
- **Port-Rollen:** Wer nur den ersten Port einer Gruppe ändert, lässt die Rollen
  der übrigen Ports unberührt. `portrole lan3 wan` nimmt den Port aus seiner
  bisherigen Gruppe.
- **SSH-Befehle:** `flash` räumt bei Strg-C oder Verbindungsabbruch auf.
  `channel autofix` und `channel mesh` gehen auch auf Geräten mit nur einem
  Band.
  Quelle: [neanderfunk-banner](https://github.com/Neanderfunk/packages/tree/fc9ae40/neanderfunk-banner)

## Pakete je Gerät

- **USB:** Die USB-Pakete richten sich jetzt nach Port und Flash. Viele Geräte
  mit USB-Port und genug Flash bekommen sie neu, etwa der UniFi AC Pro. Geräte
  mit 64 MB RAM haben sie nicht mehr.
- **Geräte mit 64 MB RAM:** Alle bekommen jetzt das schlankere Paket-Set. Es
  spart Speicher, damit sie stabiler laufen.

## Bekannte Einschränkungen

- Änderungen an Name oder Standort erscheinen bis zu eine Minute später auf der
  Karte.
- Auf Geräten mit 64 MB RAM fehlt mit dem schlankeren Paket-Set auch WPA3/OWE ("Freifunk verschluesselt").
- Xiaomi Redmi AX6S: Von 2023.2 auf diese Version geht es nur von Hand.
  Linksys E8450 (UBI) bekommt weiter keine automatischen Updates.
- Extreme Networks AP3825i: Nach dem Update kann der erste Start bis zu
  10 Minuten dauern. Bitte solange nicht den Strom ziehen.
- Alles Weitere wie bei
  [`26120519sta`](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2025.1.3-11-gac283df_26120519sta).
