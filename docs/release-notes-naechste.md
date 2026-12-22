# Sammelliste für die nächsten Release Notes (Sackgasse v2021.x)

Stichpunkte seit `24112325sackgasse`. Wird beim Release in
`release-notes-<version>.md` überführt und dann geleert.

- Nodeplacer: die stündliche Meldung "kein Manifest auf den Mirrors" ist nur
  noch eine Info im Log, kein Fehler.
- Watchdog des Hotfix-Pakets: wer ihn zur Laufzeit abschaltet, bekommt keinen
  Reboot mehr.
- Autoupdater: bricht feindliche Antworten eines Mirrors sofort ab (überlange
  Zeile, mehr als 1 MiB, mehr als 64 Signaturen) statt bis zum Timeout zu
  warten, und meldet eine Antwort ohne Manifest als solche. Schützt Geräte
  mit 32 MB RAM vor Speichermangel durch eine endlose Antwort.
- DNS (dnsmasq): sieben Sicherheitsfixe aus dem Dezember 2026, soweit es
  die Fehler in der alten dnsmasq-Version der Sackgasse gibt.
- Wöchentlicher Neustart: kein unnötiger Neustart mehr, wenn ntp erst während
  der Wartezeit kommt.
- Neu: Neustart, wenn `/tmp` zweimal hintereinander (alle 7 Minuten) zu
  mindestens 80 % voll ist, nicht während eines Updates. Abschaltbar über
  `hotfix.tmp_full`.
- Bricht ein Update nach dem Start von sysupgrade ab, laufen Netz und Dienste
  von selbst wieder an. Bisher blieb der Knoten bis zum Neustart von Hand ohne
  Netz.
- Der Neustart durch Watchdog und Checks klappt auch, wenn der Speicher so
  knapp ist, dass sich kein Prozess mehr starten lässt.
- linkcheck: ein hängendes `iw` legt die Prüfung nicht mehr dauerhaft lahm.
- Statusseite: der Zwischenspeicher für Gateway-Namen ist begrenzt.
