# Firmware-Konfiguration Neanderfunk

Freifunk-Firmware für Freifunk Düsseldorf-Flingern und Freifunk im Neanderland
(Neanderfunk), gebaut mit Gluon. Dieses Repository ist die **Konfiguration**:
Site-Templates, Domains, Targets, eigene Patches und Schlüssel. Gebaut wird mit
[Neanderfunk/ParallelBuildsystem](https://github.com/Neanderfunk/ParallelBuildsystem);
wie dessen `build.sh` arbeitet, steht dort in `docs/build-sh.md`. Die Patches,
die auch anderen nützen, liegen in eigenen Repos, siehe `patches/README.md`.

**Stand 30.12.2026:** Standard-Branch ist `v2026.1.x` (Gluon 2026.1). Daraus kommt
die aktuelle stable-Firmware `26122905sta`. Der Vorgänger ist `v2025.1.x`.

Bis September 2026 hieß dieses Repository `Neanderfunk/firmware`. Alte Links und
Git-Remotes leitet GitHub auf `Neanderfunk/FirmwareConfigs` weiter.

Ein Messbericht zu Build-Zeiten und zum Parallelbetrieb (golden tree,
rootless overlayfs Worker) samt Rohdaten liegt im
[ParallelBuildsystem unter `docs/parallel-builds/`](https://github.com/Neanderfunk/ParallelBuildsystem/tree/main/docs/parallel-builds).

## Bauen

### Voraussetzungen

- Die Abhängigkeiten von Gluon 2026.1 (siehe Gluons „Getting Started“), dazu
  `ecdsautils` (signiert die Manifeste), `lua5.1`, `python3` (Collector,
  optional), `rsync` und `tmux` oder `screen`.
- OpenWrt übersetzt seit 24.10 BPF-Programme und braucht
  dafür auf dem Host `clang` und `llvm`, außerdem `libelf-dev`, `libssl-dev`,
  `zlib1g-dev`, `libncurses5-dev`, `python3-dev` und `python3-pyelftools`.
  Ohne sie bricht der Bau nach über hundert Paketen ab.
- Dieser Zweig (`v2026.1.x`) pinnt Gluon in `build.conf` (`GLUON_COMMIT`).
- **Neu gegenüber 2025.1:** OpenWrt 25.12 signiert die Paketfeeds (apk) mit
  einem eigenen Schlüssel. Der öffentliche Teil steht in `buildkeys/`
  (`APK_PUBKEY_FILE`), den privaten braucht der Build-Host, sein Pfad steht in
  `build.local.conf` (`APK_SIGNKEY_FILE`). Wer selbst baut, legt ein eigenes
  Paar an, siehe `docs/build-sh.md` im ParallelBuildsystem, Kapitel 3.5.
- Parallelbetrieb (`WORKERS` > 1) braucht zusätzlich rootless overlayfs, siehe
  `docs/build-sh.md` im ParallelBuildsystem, Kapitel 7.9. Fehlt es, bricht
  `build.sh` ab; seriell baut es dann nur mit `--force` oder `WORKERS=1`.
- `build.sh` prüft vorab die eigenen Werkzeuge, die Schlüssel und den
  Parallelbetrieb und nennt alles Fehlende auf einmal. Die Abhängigkeiten von
  Gluon und OpenWrt prüft es nicht.

### Einrichten

Beide Repos nebeneinander:

```
git clone https://github.com/Neanderfunk/ParallelBuildsystem
git clone https://github.com/Neanderfunk/FirmwareConfigs -b v2026.1.x
cd FirmwareConfigs
```

Gebaut wird in diesem Verzeichnis; `gluon/`, `images/` und die übrigen
Arbeitsverzeichnisse entstehen hier. Welcher Stand des Buildsystems einen
Lauf gebaut hat, steht in `site/build-info.txt` neben den Images.

Den Gluon-Baum (`gluon/`) legt `build.sh` beim ersten Lauf selbst an: ein
voller `git clone` des Branches aus Spalte 2 der Sites-Datei. Eine andere
Quelle, etwa ein lokaler Spiegel, geht über `GLUON_REPO` (Umgebung oder
`build.local.conf`).

### Aufruf

```
../ParallelBuildsystem/build.sh --detach build.conf targets.conf domains-multi-bro.conf [target ...] [--resume | --restart] [--force]
```

`--detach` startet den Lauf in einer tmux-Sitzung und verbindet sofort
(lösen mit Strg-b d).

| Datei | sagt |
|---|---|
| `build.conf` | *wie* gebaut wird: Version, Aufräumen, `WORKERS`, Baureihenfolge |
| `build.local.conf` | optional, hostspezifisch, nicht im Repo (etwa `WORKERS=6`) |
| `*.local.conf` | eigene Auswahlen eines Hosts, etwa `domains-turnaround.local.conf`; von Git ignoriert, damit `build-info.txt` den Checkout als sauber meldet |
| `targets.conf` | welche Hardware (`GLUON_TARGETS`, `-` davor schaltet aus) |
| `targets-probe.conf` | kleine Auswahl für die ersten Bauten mit 2026.1 (`scripts/bau broken 2026.1 --targets targets-probe.conf`) |
| `targets-testbed.conf` | Targets mit Testgerät und das der FRITZ!Box 4040, für Zwischenstände (`scripts/bau broken 2026.1 --targets targets-testbed.conf`) |
| `domains-multi-bro.conf` | welche Domains: `SITES_FILE`, `DOMAINS_INCLUDE`/`EXCLUDE`; Branch broken, `domains-multi.conf` für stable |
| `sites.nefall.multi*` | die Bauzeilen (mit und ohne SSH-Schlüssel), Vorlage `templates/multidomain/` |

Targets auf der Kommandozeile ersetzen die aus `targets.conf`. Ein
abgebrochener Lauf wird mit `--resume` fortgesetzt oder mit `--restart`
verworfen. Die Images landen in `images/images-<epoch>/`, dazu die
Laufdaten in `buildinfo/`.

Sites-Dateien: **Zeilenumbrüche im UNIX-Format**, jede Zeile mit `LF`
abgeschlossen.

## Branches und Varianten

Gebaut wird je Lauf ein Autoupdater-Branch, als Zeile in der Sites-Datei:

- **broken**: Testversionen (`sites.nefall.multi.bro`), Version endet auf `bro`.
- **stable**: das Release für alle Knoten (`sites.nefall.multi`), Version
  endet auf `sta`.

Jeder Branch kommt in zwei Varianten:

- **ffnef-multi**: die normale Firmware, ohne SSH-Schlüssel, mit Config-Mode.
- **ffnef-multi-key**: mit den SSH-Schlüsseln der Admins
  (`buildkeys/multidomain.sshkeys`), ohne Config-Mode (`SETUP_SKIP`). Nur für
  Administratoren, nicht ohne Rücksprache verwenden.

## Signaturen

Der Buildbot signiert die Firmware mit einem Schlüssel, der öffentlich ist
(`buildkeys/untrustworthy-buildbot-signkey.*`). Das sichert nur den
Download-Weg ab, nicht die Integrität der Firmware. broken verlangt eine
Signatur, stable vier (`good_signatures` in `templates/common/site.conf`),
also drei Signaturen von Maintainern neben der des Buildbots.

## Development

Syntax von `site.conf` und `image-customization.lua` der Templates in
Sekunden prüfen, ohne Bau (die semantische Prüfung macht Gluon beim `make`):

    ../ParallelBuildsystem/tests/check-site-conf.sh

`build.sh` ruft sie vor jedem Lauf selbst auf.

## Lizenz

Kleinteilig nach Pfaden, siehe `LICENSE`: Patchdateien unter der Lizenz des
gepatchten Projekts, die Texte der Oberfläche (`i18n/`, Formulierungen von
Lutz Wulfestieg) und die Dokumentation unter CC BY-SA 4.0, alles Übrige
BSD-3-Clause.
