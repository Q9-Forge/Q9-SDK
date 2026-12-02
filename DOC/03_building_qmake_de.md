# 3 Bauen mit qmake – Konfiguration

English version: [03_building_qmake.md](03_building_qmake.md)

Dieses Kapitel beschreibt, wo qmake seine Konfiguration findet, wie die
Konfigurationsnamen (die drei Buchstaben) aufgebaut sind und wie die
Konfiguration später zusammengesetzt werden soll.
**Stand: Entwurf; die Buchstaben der Tabellen sind beschlossen.**

## 3.1 Wo qmake die Konfiguration sucht

Die erste gefundene Datei gilt:

1. `-C VERZEICHNIS` auf der Kommandozeile: `VERZEICHNIS/qmake.conf`.
2. `$Q9SDK/Q9/SYS/qmake.conf`, wenn `Q9SDK` gesetzt ist. Das ist die
   Standardstelle; sie hat Vorrang vor dem `TOOLCHAIN_FILE` eines Projekts.
3. Nur macOS: `$Q9SDK/macOS/<ARM64 oder x86_64>/SYS/qmake.conf` (älterer Pfad).
4. `TOOLCHAIN_FILE` aus dem `q9makefile` des Projekts.
5. Nur bei Ziel-Builds mit `TARGET_ARCH`: `$Q9SDK/Q9/<TARGET_ARCH>/SYS/qmake.conf`.

Auf Q9 selbst liegt die Datei fest unter `/dd/SYS/qmake.conf`. Mit `qmake -vv`
zeigt qmake, welche Datei es geladen hat.

## 3.2 Der Konfigurationsname

Eine Konfiguration heißt `<System><Compiler><Ziel>`, drei Buchstaben:

- 1. Buchstabe: das System, **auf dem** gebaut wird.
- 2. Buchstabe: der **Compiler**.
- 3. Buchstabe: das System, **für das** gebaut wird (dort läuft das Ergebnis).

Die Systembuchstaben stehen in einer einzigen Tabelle und gelten an Stelle 1
und an Stelle 3. Jeder Buchstabe steht dort nur einmal und wird nie
wiederverwendet.

| Buchstabe | System | Ordner in `DEVTOOLS/` | Stand |
|---|---|---|---|
| `A` | macOS, Apple Silicon (ARM64) | `MACOS_ARM64` | in Gebrauch |
| `I` | macOS, Intel (x86_64) | `MACOS_X86_64` | in Gebrauch |
| `W` | Windows 11 (x86_64) | `WINDOWS_X86_64` | in Gebrauch |
| `L` | Linux Debian (x86_64) | `LINUX_X86_64` | in Gebrauch |
| `R` | Linux Raspberry OS, 64 Bit (ARM64) | `LINUX_ARM64` | in Gebrauch |
| `H` | Linux Raspberry OS, 32 Bit (armhf) | `LINUX_ARM32` | in Gebrauch (früher `R32`) |
| `Q` | Q9 auf 68k | `Q9_68K` | in Gebrauch |
| `P` | Q9 auf x86 | `Q9_X86` | in Gebrauch |
| `M` | Q9 auf ARM64 | `Q9_ARM64` | beschlossen, noch ohne Konfiguration |
| `V` | Q9 auf RISC-V | `Q9_RISCV` | in Gebrauch (`LQV`) |

Der Buchstabe an Stelle 2 (Compiler) hat eine eigene Tabelle:

| Buchstabe | Compiler | Stand |
|---|---|---|
| `C` | clang | in Gebrauch |
| `G` | gcc | in Gebrauch |
| `Q` | QCC | in Gebrauch |
| `M` | nativer Compiler (CC) auf Q9/68k | in Gebrauch |
| `X` | Cross-Compiler (nur 68k) | in Gebrauch |

Beispiele: `ACA` = macOS ARM64 mit clang für macOS ARM64; `ACI` = macOS ARM64
mit clang für macOS Intel (Cross); `AQQ` = macOS ARM64 mit QCC für Q9/68k;
`QQQ` = QCC nativ auf Q9/68k; `LQV` = Linux x86_64 mit QCC für Q9/RISC-V.

**Es gibt nicht jede mögliche Kombination.** Eine Konfiguration existiert nur,
wenn sie in `qmake.conf` steht. Die Namen dort entstehen nach Bedarf.

### Umbenannte Namen (seit Version 0.23)

| Heute | Neu | Grund |
|---|---|---|
| `R32` | `HGH` | Folgt dem Schema; `H` = Raspberry OS 32 Bit. |
| `LVR` | `LQV` | `R` war doppelt belegt (Raspberry und RISC-V); RISC-V bekommt `V`, der Compiler ist QCC. |

### Namen, die in `q9makefile`s benutzt werden

Zwölf davon standen nicht in `qmake.conf` und sind jetzt eingetragen (Version 0.22):
`ICI`, `IQQ`, `RQQ`, `AQP`, `LQP`, `WQP`, `PQP`, `QQP` sowie `AXQ`, `LXQ`, `WXQ`
(Cross-Compiler) und `QMQ` (nativer Compiler). Die Werte der x86-Ziele (`AQP`,
`LQP`, `WQP`, `PQP`, `QQP`) sind aus den 68k-Profilen und den `q9makefile`s
abgeleitet und noch zu prüfen, vor allem Ausgabeordner und Bibliotheken von `QQP`.

## 3.3 Geplante Struktur der Konfiguration (Entwurf)

Heute enthält jede Section alle Werte selbst; die Ziel-Werte (`TARGET_*`,
`DEFS`, `LIBS`) stehen mehrfach identisch in `AQQ`, `LQQ` und `WQQ`. Geplant
ist, die Konfiguration aus Bausteinen zusammenzusetzen:

- **Host** (OS und CPU des Rechners, auf dem gebaut wird):
  `[host: macOS ARM64]`. Er legt zum Beispiel `HOST_CC`, den Ausgabeordner
  `DEVTOOLS/<System>/BIN` und die Pfadschreibweise fest.
- **Ziel** (Compiler, OS und CPU): `[target: QCC Q9 68K]`.

Ein Ziel hat drei Ebenen; `*` steht für „beliebig“:

| Ebene | Beispiel | Enthält |
|---|---|---|
| nur Compiler | `[target: QCC * *]` | Aufruf, Basis-Flags |
| nur Plattform | `[target: * Q9 68K]` | CPU-Typ, Header, Ausgabeverzeichnis |
| Compiler + Plattform | `[target: MWCC Q9 68K]` | was für genau diese Kombination abweicht |

Es gilt der genaueste Eintrag. Definieren zwei gleich genaue Einträge denselben
Wert, meldet qmake einen Fehler; der Widerspruch wird dann im
Kombinations-Eintrag entschieden. Nicht jede Kombination wird angelegt, nur die
gültigen und die, die etwas Besonderes brauchen. `TARGET_CC` wird aus dem Host
abgeleitet (`$(HOST_BIN)/qcc`), damit es nicht pro Host wiederholt wird.

Die dreibuchstabigen Namen bleiben als Kurzname erhalten, damit bestehende
`q9makefile`s weiterlaufen.

**Stand:** qmake (Version 0.21, Q9-QCC) kann das schon: Die drei Buchstaben
wählen Host, Compiler und Ziel aus den Tabellen `[letters: system]` und
`[letters: compiler]`; qmake lädt die passenden Blöcke `[host: OS CPU]` und
`[target: COMPILER OS CPU]` vom allgemeinen zum genauen. Ein Abschnitt mit dem Namen
der Konfiguration (zum Beispiel `[AQQ]`) hat Vorrang, damit einzelne Konfigurationen
ausdrücklich bleiben können. Mit `qmake -P NAME --dump-config` sieht man die
ausgewerteten Werte. Die Datei `toolchains/qmake.blocks.conf` in Q9-QCC enthält
20 der 23 Konfigurationen als Blöcke und liefert dieselben Werte wie `qmake.conf`
(Test `tests/blocks_test.sh`); die Cross-Compiler-Profile `AXQ`, `LXQ` und `WXQ`
weichen nur in den Host-Flags ab, die sie nicht benutzen. Noch **nicht** umgestellt:
`Q9/SYS/qmake.conf` bleibt vorerst die ausdrückliche Fassung.

## 3.4 Umgebung (Entwurf)

Ein Script `q9env.sh` (macOS, Linux) und eine Entsprechung für Windows im
SDK-Wurzelverzeichnis setzt die Umgebung für die jeweilige Shell:

- `Q9SDK` aus dem Ort des Scripts,
- `PATH` um `DEVTOOLS/<System>/BIN`,
- `Q9_HOST` (Buchstabe aus der Tabelle oben, aus `uname` ermittelt) und
  `Q9_HOSTDIR` (zum Beispiel `MACOS_ARM64`).

Ein Aufruf mit Konfigurationsnamen (`q9env.sh AQQ`) setzt zusätzlich
`Q9_CONFIG`; der erste Buchstabe muss zum erkannten Host passen. Ein Script wird
einer festen Einstellung im System vorgezogen, weil es mehrere SDK-Stände
nebeneinander erlaubt und keine Administratorrechte braucht.


## 3.5 Cross-Compiler: Wine und Umgebung

Der Cross-Compiler (`X`) ist ein Windows-Programm. Ob es direkt oder über Wine
läuft, entscheidet die Konfiguration, nicht der Aufrufer: Jedes Profil setzt ein
Vorsatz-Kommando `WINE_RUN` vor den Aufruf (`arch -x86_64 wine` auf macOS ARM64,
`wine` auf Linux, leer auf Windows). Das Programm selbst und seine Verzeichnisse
kommen aus der Umgebung der Maschine: `EXT_CC` (Programm), `EXT_DEFS` und
`EXT_LIBS`. Im Repo stehen damit keine Pfade einer bestimmten Maschine.

Wine erwartet für Argumente Windows-Pfade. Das kann qmake nicht selbst
umschreiben; ein kleines Wrapper-Script soll das übernehmen. Heute geben die
Variablen in `tools/target_env.sh` von Q9-QCC (`Q9_REF_WINE`,
`Q9_REF_WINEPREFIX`, `Q9_REF_ARCH`, `Q9_REF_DRIVE`) die Vorlage.

**Offen:** Das Wrapper-Script ist noch nicht geschrieben. `q9env.sh` soll `EXT_CC`,
`EXT_DEFS` und `EXT_LIBS` aus einer lokalen Datei setzen.
