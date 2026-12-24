# Release Notes 24112329sackgasse

**Neanderfunk-Firmware "Sackgasse" auf Basis von Gluon 2021.1**

Version `24112329sackgasse`.

Die Sackgasse ist die Firmware für Router, die unsere aktuelle Firmware nicht
mehr vertragen, vor allem Geräte mit 4 MB Flash und 32 MB RAM. Welche das
sind, steht in den
[Release Notes 24112319sackgasse](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2021.1.2-21-g71345033_24112319sackgasse).

**Auto-Update:** Router im Zweig `sackgasse` mit eingeschaltetem Auto-Update
holen sich diese Version von selbst. Die Einstellungen bleiben erhalten.
Verteilt wird sie seit dem 24.12.2026.

Diese Release Notes beschreiben, was sich seit `24112325sackgasse`
([Release Notes](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2021.1.2-21-gb238f62e_24112325sackgasse))
geändert hat. Für die Zwischenstände, darunter `24112328sackgasse`, gab es kein
eigenes Release. Gluon, OpenWrt und die Liste der Geräte sind unverändert.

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
| Gluon | [`3181e496`](https://github.com/freifunk-gluon/gluon/commit/3181e496f4b79234beec1a90ed9fca206a6708c7) (Zweig v2021.1.x), wie 24112325sackgasse; im Image `gluon-v2021.1.2-21-gf1d6dcc1+` |
| Site und Build | [FirmwareConfigs `9eb4e9d`](https://github.com/Neanderfunk/FirmwareConfigs/tree/9eb4e9d) (vorher `e7ab31e`) |
| Paketfeed | [Neanderfunk/packages `793b814`](https://github.com/Neanderfunk/packages/tree/793b814) (vorher `ef98e71`) |
| Patches | [gluon-patches-packages `1957f5e`](https://github.com/Neanderfunk/gluon-patches-packages/tree/1957f5e) (vorher `f226a7f`), [gluon-patches-hardware `9c233b6`](https://github.com/Neanderfunk/gluon-patches-hardware/tree/9c233b6) (vorher `8d2460c`), [gluon-patches-fixes `e1c79a5`](https://github.com/Neanderfunk/gluon-patches-fixes/tree/e1c79a5) (vorher `9941d30`) |
| Targets | `ar71xx-tiny`, `ar71xx-generic` |

## Kurz für Nutzer

- **Sicherheitsfixe** für den DNS-Cache des Routers.
- **Abgebrochene Updates** lassen den Router nicht mehr ohne Netz zurück.
- **Bei Speichermangel** startet der Router zuverlässiger neu, statt hängen zu
  bleiben. Das hilft vor allem Geräten mit 32 MB RAM.

## Sicherheit

- **DNS (dnsmasq):** sieben Sicherheitsfixe aus dem Dezember 2026, soweit es die
  Fehler in der alten dnsmasq-Version der Sackgasse gibt.
  Quelle: [security/userspace-backports](https://github.com/Neanderfunk/gluon-patches-fixes/tree/e1c79a5/security)
- **Autoupdater:** Überlange oder endlose Antworten eines Update-Servers bricht
  der Router sofort ab, statt bis zum Timeout zu warten. Das schützt Geräte
  mit 32 MB RAM vor Speichermangel. Kommt etwas anderes als ein Manifest,
  steht das jetzt so im Log.

## Updates und Selbstprüfung

- **Abgebrochenes Update:** Bricht ein Update nach dem Start von sysupgrade ab,
  laufen Netz und Dienste von selbst wieder an. Bisher blieb der Router bis
  zum Neustart von Hand ohne Netz.
- **Voller Arbeitsspeicher:** Der Router startet neu, wenn `/tmp` zweimal
  hintereinander (alle 7 Minuten) zu mindestens 80 % voll ist, aber nicht
  während eines Updates. Abschaltbar über `hotfix.tmp_full`.
- **Neustart bei Speichermangel** klappt auch dann, wenn sich kein Prozess mehr
  starten lässt.
- **Watchdog:** Wer ihn im laufenden Betrieb abschaltet, bekommt keinen Neustart
  mehr.
- **Wöchentlicher Neustart:** kein unnötiger Neustart mehr, wenn die Uhrzeit
  erst während der Wartezeit kommt.
- **linkcheck:** Ein hängendes `iw` legt die Prüfung nicht mehr dauerhaft lahm.
  Quelle: [neanderfunk-hotfix](https://github.com/Neanderfunk/packages/tree/793b814/neanderfunk-hotfix),
  [neanderfunk-linkcheck](https://github.com/Neanderfunk/packages/tree/793b814/neanderfunk-linkcheck)

## Sonstiges

- **Nodeplacer:** Die stündliche Meldung "kein Manifest auf den Mirrors" ist nur
  noch eine Info im Log, kein Fehler.
- **Statusseite:** Der Zwischenspeicher für Gateway-Namen ist begrenzt.
