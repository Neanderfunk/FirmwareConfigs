# MLD-Querier auf br-wan: probiert, hilft nicht

Labortest vom 26.11.2026. Ergebnis: keine Änderung an der Firmware. Die Notiz
hält fest, was probiert wurde, damit die Idee nicht ohne neue Belege wieder
aufkommt.

## Die Frage

Bridges und Switches mit Multicast Snooping verwerfen Neighbor Solicitations an
eine Solicited-Node-Gruppe, sobald deren Membership abgelaufen ist. Ohne Querier
im Segment fordert niemand die Hosts auf, ihre Memberships zu erneuern. Nach
rund 260 s kann die WAN-Adresse eines Knotens dann über IPv6 unerreichbar
werden. Das zählt, sobald Knoten auf der WAN-Seite über IPv6 tunneln.

Die Idee: Ist der Knoten selbst MLD-Querier auf `br-wan`, erneuern alle Hosts im
Segment ihre Memberships, der Knoten eingeschlossen, und die WAN-Adresse bleibt
erreichbar.

In Gluon hat `br-wan` `igmp_snooping` an und `multicast_querier` aus
(`package/gluon-core/luasrc/lib/gluon/upgrade/110-network`). Getestet wurde
`uci set network.wan.multicast_querier=1` von Hand, ohne Patch am Image.

## Aufbau

- Gluon-x86-VM, Multidomain-Image v2025.1.x, WAN untagged in einem VLAN einer
  Linux-Bridge mit `multicast_snooping 1` und `mcast_vlan_snooping 0` (die
  Vorgabe von Proxmox). Die Bridge sieht einen Querier nur in einem anderen
  VLAN.
- Ein Router im WAN-VLAN leert seinen Neighbor-Eintrag und pingt die globale
  WAN-Adresse des Knotens.
- Timing wie im Feld: Membership-Intervall 260 s auf der Bridge, auf dem Knoten
  die Gluon-Vorgaben (Query-Intervall 125 s, MLDv1, IGMPv2,
  `multicast_query_use_ifaddr 0`).
- Mitschnitte am WAN-Tap. MLD-Pakete tragen einen Hop-by-Hop-Header, der Filter
  ist deshalb `ip6[6]==0`; `icmp6` allein übersieht sie.

## Ergebnis

| Schritt | Querier am Knoten | Pings nach Ablauf der Membership |
|---------|-------------------|----------------------------------|
| 1/2     | aus               | 0/2 nach 256 s (Fehler nachgestellt) |
| 3       | an                | 0/2 nach 260 s, 19 Proben über 14 min |

Warum es nicht hilft:

1. **Der Knoten beantwortet seine eigenen Queries nicht.** Er schickt alle
   125 s MLDv1 General Queries an `ff02::1`, aber kein Report des Knotens
   folgt darauf. Reports kommen, wenn die WAN-Adresse neu gesetzt wird, der
   Mitschnitt funktioniert also. Die Membership der eigenen WAN-Adresse läuft
   damit trotzdem ab, und der Kern der Idee fällt weg.
2. **Querier Election.** Die Bridge behält den Querier mit der niedrigeren
   Link-Local-Adresse (hier den im anderen VLAN) und behandelt den Port des
   Knotens nicht als Router-Port. Wirken würde der Knoten nur, wenn er die
   Election gewinnt, und dann verdrängt er den Querier des Heimnetzes. Dieser
   Fall wurde nicht getestet.

Nebenwirkung: Derselbe Schalter macht den Knoten auch zum IGMPv2-Querier, der
etwa alle 128 s von `0.0.0.0` sendet. `0.0.0.0` ist die niedrigste mögliche
Adresse und gewinnt die IPv4-Election. Für Heimnetze mit IPTV über IGMP ist das
ein Risiko.

Die Schritte 4 bis 6 des Testplans (zweiter Querier im WAN-VLAN, IGMP mit und
ohne IPv4-Querier, Mesh- und Client-Seite unverändert) liefen nicht: Der Test
endete, als Schritt 3 zeigte, dass die Änderung nicht hilft und einen echten
Nachteil hat.

## Folgerung

- Kein Firmware-Patch, `multicast_querier` auf `br-wan` bleibt aus.
- Nicht als mildere Alternative dazu anbieten, Snooping auf Bridges vor Knoten
  abzuschalten.
- Das Risiko selbst bleibt: ein Switch oder eine Bridge mit Snooping und ohne
  Querier im WAN-Segment eines Knotens. Das gehört in die Tests für Tunnel
  über IPv6.
