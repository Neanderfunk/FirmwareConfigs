# Release Notes 26121002sta

**Neanderfunk-Firmware auf Basis von Gluon v2025.1.3**

Version `26121002sta`. Ein kleines Update zu `26120519sta`: Es behebt einen
Fehler bei der Adressvergabe durch den Router, sonst ändert sich nichts.
Rund 820 Router laufen damit seit dem frühen Morgen des 11.12.2026.

**Wo es die Firmware gibt:**

- **[Community-Downloader](https://routersoftware.neanderfunk.de/)**:
  Routermodell auswählen, Image herunterladen. Für viele Geräte mit
  Installationsanleitung.
- **[Firmware-Server](https://firmware.neanderfunk.de/firmware/)**: alle Images,
  auch frühere Versionen.

**Auto-Update:** Router mit eingeschaltetem Auto-Update holen sich diese
Version von selbst. Einstellungen, Knotenname und Ort bleiben erhalten.

Diese Release Notes beschreiben, was sich seit `26120519sta`
([Release Notes](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2025.1.3-11-gac283df_26120519sta),
[Blogbeitrag](https://neanderfunk.de/schneller-online-im-freifunk-der-router-vergibt-die-adressen-jetzt-selbst/))
geändert hat.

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
| Site und Build | [FirmwareConfigs `e23b1fb`](https://github.com/Neanderfunk/FirmwareConfigs/tree/e23b1fb) (vorher `0f70cc0`) |
| Paketfeed | [Neanderfunk/packages `d34eed8`](https://github.com/Neanderfunk/packages/tree/d34eed8) (vorher `1912df9`) |
| Patches | [gluon-patches-packages `0a96b74`](https://github.com/Neanderfunk/gluon-patches-packages/tree/0a96b74), [gluon-patches-hardware `2262919`](https://github.com/Neanderfunk/gluon-patches-hardware/tree/2262919), [gluon-patches-fixes `7355966`](https://github.com/Neanderfunk/gluon-patches-fixes/tree/7355966), unverändert |

## Adressen vom eigenen Router: MTU

- **Manche Webseiten luden nicht.** Seit `26120519sta` vergibt der Router die
  IPv4-Adressen selbst. Dabei fehlte die Angabe, wie groß ein Datenpaket
  höchstens sein darf (DHCP-Option 26, Interface-MTU). Geräte mit einer
  Adresse vom Router blieben deshalb bei 1500 Byte. Über IPv4 blieben dann
  verschlüsselte Verbindungen hängen, sobald volle Pakete kamen. Betroffen
  waren Seiten, die nur über IPv4 erreichbar sind.
- **Jetzt gibt der Router 1364 Byte mit**, denselben Wert wie die Supernodes.
  Geräte mit einer Adresse von den Supernodes waren nicht betroffen.
  Quelle: [neanderfunk-ddhcpd](https://github.com/Neanderfunk/packages/tree/d34eed8/neanderfunk-ddhcpd)
- Für andere Communities: Der Wert steht in der Domain als `ddhcpd.mtu`
  (Vorgabe 1364, `0` schaltet die Option ab).

## Bekannte Einschränkungen

- Ein Gerät übernimmt den neuen Wert erst, wenn es sich seine Adresse neu
  holt. Tun muss dafür niemand etwas: Seit dem Abend des 09.12.2026 gleichen
  die Supernodes den Fehler schon aus, ohne dass sich ein Gerät neu verbinden
  muss. Dieses Update behebt ihn zusätzlich direkt im Router.
- Alles Weitere wie bei
  [`26120519sta`](https://github.com/Neanderfunk/FirmwareConfigs/releases/tag/gluon-release-v2025.1.3-11-gac283df_26120519sta).
