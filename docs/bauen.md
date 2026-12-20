# Sackgasse bauen

Der Bau (Gluon v2021.1.x, OpenWrt 19.07) läuft in einem Docker-Container mit
Ubuntu 20.04, weil OpenWrt 19.07 mit aktuellen Host-Compilern nicht baut. Er
braucht ein eigenes Verzeichnis mit eigenem Gluon-Baum; mit einem Baum für
neuere Gluon-Versionen teilt er nichts.

## Einmalig einrichten

```sh
git clone -b v2021.x https://github.com/Neanderfunk/FirmwareConfigs.git sackgasse2021.x
cd sackgasse2021.x
docker build -t nf-gluon2021-build scripts/docker
```

Platz: rund 20 GB für den Baum und rund 100 GB für die Images aller Sites
(Schätzung, 60 Sites, ar71xx-tiny und ar71xx-generic). Für die
Buildbot-Signatur braucht der Host `ecdsautils`; im Ubuntu-20.04-Container
gibt es das Paket nicht.

## Bauen

Alle aktiven Domains, als Release für den Branch `sackgasse`:

```sh
SBRANCH=26MMDDHHsg RELBRANCH=sackgasse scripts/build-local.sh --alle 2>&1 | tee build-alle.log
```

- `SBRANCH` muss über `24111216sackgasse` sortieren, sonst nehmen die Knoten
  im Feld das Release nicht als neuer an. Das Skript prüft das.
- Domains: alle nicht auskommentierten Zeilen in `sites.nefall.sackgasse`,
  je normal und `-key`.
- Targets: die aktiven aus `targets.conf`.
- Ein Fehler in einer Domain hält den Lauf nicht an; die Zusammenfassung
  steht in `images/<SBRANCH>/build-summary.txt`, die Logs in
  `build-<SBRANCH>-<site>-<target>.log`.
- Eine einzelne Site: `SBRANCH=… RELBRANCH=sackgasse scripts/build-local.sh 13_dusfl-key`.
- Testbau: `RELBRANCH=broken`, ohne `SBRANCH` setzt das Skript einen Namen,
  der unter den Feld-Releases sortiert. Einen Testknoten, der auf Branch
  `sackgasse` steht, flasht der Autoupdater sonst auf das Feld-Release
  zurück: nach dem Flash den Autoupdater abschalten.

Weitere Optionen (zusätzlicher SSH-Schlüssel nur lokal, `POST_HOOK`, `JOBS`,
`--nur-site`) stehen im Kopf von `scripts/build-local.sh`.

## Ergebnis

`images/<SBRANCH>/<site>/{sysupgrade,factory,other,site}`, je Site ein
`<RELBRANCH>.manifest` mit der Buildbot-Signatur. Die setzt
`scripts/buildbot-signieren.sh` nach dem Container auf dem Host, auch nach
einem Fehler für das, was fertig ist; ein zweiter Aufruf unterschreibt nichts
doppelt. Einen älteren Lauf nachträglich: `scripts/buildbot-signieren.sh <SBRANCH>`.

`site/` ist die zusammengebaute Site, mit der Gluon gebaut hat. Für einen
älteren Lauf lässt sie sich nachtragen, mit dem Checkout auf dem Stand des
Laufs:

```sh
SBRANCH=<lauf> RELBRANCH=sackgasse scripts/build-local.sh --nur-site --alle
```

Das baut nur die Sites neu zusammen und fasst `gluon/` nicht an.

Auf dem Firmware-Server heißen die Key-Ordner `<domain>.key`, im Bau
`<domain>-key`.
