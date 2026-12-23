# Sammelliste für die nächsten Release Notes (v2025.1.x)

Stichpunkte seit `26121002sta`, aus denen die Release Notes des nächsten
Releases entstehen. Wird beim Release in `release-notes-<version>.md`
überführt und dann geleert.

- WLAN (mt76): zehn Fixe, die in OpenWrt 24.10 noch fehlen. Fünf für den
  Empfang fehlerhafter Rahmen (mt7915/MT7981/MT7986, mt7615, mt7603,
  mt76x02, Fragment-Pfad im Mesh), dazu: ein Absturz beim Abmelden von
  Clients auf mt7915/MT7981/MT7986 behoben, ein weiterer (Client meldet
  sich mitten in einem zusammengefassten Rahmen ab) auch auf mt7615/MT7663;
  auf Geräten mit MT7663 (u.a. Archer C50 v6, WR902AC v4) bleibt
  Broadcast- und Multicast-Verkehr nicht mehr hängen; mt76x02 verliert im
  privaten WLAN nicht mehr den ersten Rahmen nach dem Verbinden. Keine CVE.
- DNS (dnsmasq): 36 Sicherheitsfixe, die in OpenWrt 24.10 fehlen, darunter
  CVE-2026-149676 (CVSS 9.2). dnsmasq ist auf jedem Knoten der DNS-Cache
  für die Clients.
- Bandbreitenbegrenzung des Mesh-VPN: erreicht jetzt die eingestellte Rate.
  Bisher bremste sie auf rund ein Viertel (Backport aus Gluon v2026.1).
- WLAN-Mesh (mac80211): Kommt ein Nachbar mit anderer Kanalbreite oder
  HT-Einstellung wieder, erfahren ath10k, ath11k und mt7915 davon und
  wählen passende Datenraten (Backport eines offenen Patches von Florian
  Maurer).
- USB-Pakete nur noch auf Geräten mit USB-Port und genug Flash; nicht auf
  Geräten mit 64 MB RAM.
- Autoupdate für Geräte, deren Name im Manifest nicht passte: Adtran
  SDG-8612/8614/8622/8632, TP-Link Archer AX80 v1, Wavlink WN536AX6 Rev a,
  Xiaomi Redmi AX6000 (Stock-Layout), Zyxel EX5601-T0 und WX5600-T0, MikroTik
  mAP lite und wAPR-2nD, GL.iNet GL-MT2500 (MaxLinear-PHY). Wer schon 2025.1 darauf hat, bekommt ab jetzt Updates.
- Xiaomi Redmi AX6S: wieder im Autoupdate, für Geräte mit dem neuen
  Flash-Layout (2025.1 über factory installiert). Von 2023.2 geht es weiter
  nur von Hand.
- MikroTik wAP G-5HacT2HnD: ath10k statt ath10k-ct, wegen des Mesh auf 5 GHz.
  MikroTik wAP ac: speichersparende ath10k-Variante.
- Geräte mit 64 MB RAM: alle gebauten in den lowmem-Listen (weniger
  Zusatzpakete, dafür stabiler).
- Domainhelper 0.17 und respondd 3: der letzte Domainwechsel nennt die
  Schnittstelle, Brücken melden eigenen VPN-Zugang und Nachbar-Uplink.
- domainhelper/offlinescan: Eingabeformate von Nachbarn und Scans strenger.
- Config-Mode: Begrüßung ohne "Nachbar-Communities", die Firmware ist für
  die Orte in der Auswahl darunter (Wortlaut Content).
- Autoupdater: bricht feindliche Antworten eines Mirrors sofort ab (überlange
  Zeile, mehr als 1 MiB, mehr als 64 Signaturen) statt bis zum Timeout zu
  warten, und meldet eine Antwort ohne Manifest als solche. Gleiche Prüfung,
  wie sie der Nodeplacer seit Monaten nutzt.
- Nodeplacer: ein Lebenszeichen ohne Manifest steht als Info statt als
  Fehler im Log.
- Client-WLAN per ap-timer oder WLAN-Taster abgeschaltet: führt nicht mehr
  nach rund 15 Minuten zu einem Neustart. Der ap-timer schaltet erst, wenn die
  Uhr per ntp gestellt ist.
- Wöchentlicher Neustart: kein unnötiger Neustart mehr, wenn ntp erst während
  der Wartezeit kommt.
- Neu: Neustart, wenn `/tmp` zweimal hintereinander (alle 7 Minuten) zu
  mindestens 80 % voll ist, nicht während eines Updates. Abschaltbar über
  `hotfix.tmp_full`.
- Domainhelper 0.18: Knoten pendeln nicht mehr zwischen zwei Domains, die am
  selben Kabel hängen. Getrennt wird nur noch der betroffene Port statt der
  ganzen Mesh-Bridge, bei mehreren Domain-Brücken jede für sich.
- Port-Rollen: Wer nur den ersten Port einer Gruppe ändert, lässt die Rollen
  der übrigen Ports unberührt.
- Setup-Seite: Privates WLAN und Client-/Mesh-WLAN lassen sich in einem
  Speichervorgang ändern, ohne dass eine der Änderungen verloren geht.
- Bricht ein Update nach dem Start von sysupgrade ab, laufen Netz und Dienste
  von selbst wieder an. Bisher blieb der Knoten bis zum Neustart von Hand ohne
  Netz.
- Der Neustart durch Watchdog und Checks klappt auch, wenn der Speicher so
  knapp ist, dass sich kein Prozess mehr starten lässt.
- linkcheck: ein hängendes `iw` legt die Prüfung nicht mehr dauerhaft lahm.
- `flash`: räumt bei Strg-C oder Verbindungsabbruch auf. `channel autofix` und
  `channel mesh`: gehen auch auf Geräten mit nur einem Band. `portrole lan3
  wan` nimmt den Port aus der bisherigen Gruppe.
- Statusseite: der Zwischenspeicher für Gateway-Namen ist begrenzt.
- respondd: Der Cache für Abfragen greift wieder. Karte, Statusseite und
  Nachbarknoten lösen damit weniger Rechenarbeit auf dem Knoten aus.
  Änderungen an Name oder Standort erscheinen bis zu eine Minute später.
- ddhcpd (IPv4-Adressen für Clients): startet nach `gluon-reload` wieder mit.
  Bisher lief er danach ohne Verbindung zu den anderen Knoten weiter, bis zum
  nächsten Neustart des Dienstes.
- Mesh am LAN: Auf Geräten mit mehreren einzelnen LAN-Ports und eigener
  LAN-MAC (gefunden am Mercusys MR80X v2) fallen die LAN-Ports beim Neuladen
  des Netzwerks nicht mehr kurz aus dem Mesh.
