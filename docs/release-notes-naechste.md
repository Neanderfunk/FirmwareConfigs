# Sammelliste für die nächsten Release Notes (v2025.1.x)

Stichpunkte seit `26121002sta`, aus denen die Release Notes des nächsten
Releases entstehen. Wird beim Release in `release-notes-<version>.md`
überführt und dann geleert.

- WLAN (mt76): fünf Fixe für den Empfang fehlerhafter Rahmen, die in
  OpenWrt 24.10 noch fehlen (mt7915/MT7981/MT7986, mt7615, mt7603,
  mt76x02, Fragment-Pfad im Mesh). Keine CVE.
- WLAN-Mesh (mac80211): Kommt ein Nachbar mit anderer Kanalbreite oder
  HT-Einstellung wieder, erfahren ath10k, ath11k und mt7915 davon und
  wählen passende Datenraten (Backport eines offenen Patches von Florian
  Maurer).
- USB-Pakete nur noch auf Geräten mit USB-Port und genug Flash; nicht auf
  Geräten mit 64 MB RAM.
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
