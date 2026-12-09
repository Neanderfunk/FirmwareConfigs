# Release Notes 24112325sackgasse

**Neanderfunk-Firmware "Sackgasse" auf Basis von Gluon 2021.1**

Version `24112325sackgasse`.

Die Sackgasse ist die Firmware für Router, die unsere aktuelle Firmware nicht
mehr vertragen, vor allem Geräte mit 4 MB Flash und 32 MB RAM. Welche das
sind, steht in den
[Release Notes 24112319sackgasse](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2021.1.2-21-g71345033_24112319sackgasse).

**Wo es die Firmware gibt:** auf dem
[Firmware-Server](https://firmware.neanderfunk.de/firmware/sackgasse/), nach Ort
sortiert.

**Auto-Update:** Router im Zweig `sackgasse` mit eingeschaltetem Auto-Update
holen sich diese Version von selbst. Die Einstellungen bleiben erhalten.

Diese Release Notes beschreiben, was sich seit `24112319sackgasse` geändert
hat. Für die Zwischenstände, darunter `24112322sackgasse`, gab es kein eigenes
Release. Gluon und OpenWrt sind unverändert.

Die Zusammenfassung ohne Technikdetails steht im
[Blogbeitrag](https://neanderfunk.de/update-fuer-unsere-aeltesten-router-neues-batman-adv-und-ein-zweites-standbein/).

Rückmeldungen bitte an:

- Matrix: [#freifunk:neanderfunk.de](https://matrix.to/#/#freifunk:neanderfunk.de)
- E-Mail: [projekt@neanderfunk.de](mailto:projekt@neanderfunk.de)
- Mastodon: [@neanderfunk@nrw.social](https://nrw.social/@neanderfunk)
- Telegram: [Neanderfunk-Gruppe](https://t.me/+_rWKhNAJyvg5MWY0)

## Basis

| | |
|---|---|
| Gluon | [`3181e496`](https://github.com/freifunk-gluon/gluon/commit/3181e496f4b79234beec1a90ed9fca206a6708c7) (Zweig v2021.1.x), wie 24112319sackgasse; im Image `gluon-v2021.1.2-21-gb238f62e+` |
| Site und Build | [FirmwareConfigs `e7ab31e`](https://github.com/Neanderfunk/FirmwareConfigs/tree/e7ab31e) |
| Paketfeed | [Neanderfunk/packages `ef98e71`](https://github.com/Neanderfunk/packages/tree/ef98e71) |
| Patches | [gluon-patches-packages `f226a7f`](https://github.com/Neanderfunk/gluon-patches-packages/tree/f226a7f), [gluon-patches-hardware `8d2460c`](https://github.com/Neanderfunk/gluon-patches-hardware/tree/8d2460c), [gluon-patches-fixes `9941d30`](https://github.com/Neanderfunk/gluon-patches-fixes/tree/9941d30) |
| Targets | `ar71xx-tiny`, `ar71xx-generic` |

## Kurz für Nutzer

- **Weitere Supernodes vorbereitet:** Die Router kennen zwei zusätzliche
  Supernode-Namen als Platzhalter. Gehen dort Supernodes in Betrieb, verteilt
  sich das Netz auf mehr Server, ohne dass die Sackgasse neu gebaut werden
  muss.
- **Sicherheitskorrektur** im Linux-Kernel (CVE-2026-139281, IPv6).
- **Stabiler im Mesh:** Ein Router erkennt Nachbarn, zu denen die Verbindung
  zwar besteht, über die aber nichts mehr ankommt, und löscht diese
  Verbindung, damit sie neu entsteht.
- **Kein ddhcpd:** Anders als unsere aktuelle Firmware vergeben diese Router
  ihre Adressen nicht selbst. Sie beziehen sie weiter von den Supernodes.

## Supernodes und Adressen

- **Reserve-Supernodes** `carme` und `ananke` stehen hinter `lysithea` in der
  Firmware. Ein Router verbindet sich nur mit Supernodes, die in seiner
  Firmware stehen.
- **IPv4 je Ort:** Das Client-Netz ist `10.NN.0.0/16`, `NN` ist die Nummer des
  Orts ohne führende Null. Bisher galt für alle `10.0.0.0/8`.
- **next_node:** Die eigene Statusseite ist unter `10.NN.0.1` erreichbar. Name
  (`nextnode`, `nn`) und IPv6-Adresse bleiben.
- **respondd** antwortet wieder auf Gluons Standard-Multicastgruppen
  (`ff02::2:1001`, `ff05::2:1001`).

## Sicherheit

- **CVE-2026-139281** (Linux, IPv6-conntrack) geschlossen.
  Quelle: [security/kernel-ipv6-conntrack-nhoff](https://github.com/Neanderfunk/gluon-patches-fixes/tree/9941d30/security)
- **SSH mit ed25519:** dropbear 2020.81 aus OpenWrt 21.02 statt 2019.78; der
  Zugang der Admins läuft jetzt auch mit ed25519-Schlüsseln.
  Quelle: [security/dropbear-2020.81](https://github.com/Neanderfunk/gluon-patches-fixes/tree/9941d30/security)

## linkcheck 3

- **Stumme Mesh-Nachbarn:** Ein neuer Check findet Nachbarn, deren Mesh-Link
  besteht, über den aber kein Unicast mehr ankommt, und löscht deren Eintrag
  einzeln.
- **Anycast-Check auch über die ULA-Adresse** (`::ac1`). Fällt das öffentliche
  IPv6-Prefix weg, startet der Router deshalb nicht mehr neu.
  Quelle: [neanderfunk-linkcheck](https://github.com/Neanderfunk/packages/tree/ef98e71/neanderfunk-linkcheck)

## Schlüssel

- SSH-Schlüssel auf ed25519 umgestellt: `adorfer`, `alex`, `mhl`,
  `pharmajoe`; dazu `wrench`.
- Signierer `mhl` und `wrench` neu, neuer Signierschlüssel `Neanderfunk`; der
  Zweig `sackgasse` verlangt jetzt 4 Signaturen.
  Quelle: [FirmwareConfigs buildkeys](https://github.com/Neanderfunk/FirmwareConfigs/tree/e7ab31e/buildkeys)

## Sonstiges

- Kommentare werden beim Bau aus den Shell-Dateien aller Feed-Pakete entfernt
  (mehr Platz im Flash).
- Init-Skript für zram berichtigt (fehlendes Leerzeichen in `start()`).
