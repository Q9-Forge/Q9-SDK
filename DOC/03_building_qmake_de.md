# 3 Bauen mit qmake – Konfiguration

English version: [03_building_qmake.md](03_building_qmake.md)

Dieses Kapitel beschreibt, wo qmake seine Konfiguration findet, wie die
Konfigurationsnamen (die drei Buchstaben) aufgebaut sind und wie die
Konfiguration später zusammengesetzt werden soll.
**Stand: Entwurf. Die Buchstaben, die mit „Vorschlag“ markiert sind, sind noch
nicht beschlossen.**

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
| `H` | Linux Raspberry OS, 32 Bit (armhf) | `LINUX_ARM32` | Vorschlag (heute `R32`) |
| `Q` | Q9 auf 68k | `Q9_68K` | in Gebrauch |
| `P` | Q9 auf x86 | `Q9_X86` | in Gebrauch |
| `M` | Q9 auf ARM64 | `Q9_ARM64` | Vorschlag |
| `V` | Q9 auf RISC-V | `Q9_RISCV` | Vorschlag |

Der Buchstabe an Stelle 2 (Compiler) hat eine eigene Tabelle:

| Buchstabe | Compiler | Stand |
|---|---|---|
| `C` | clang | in Gebrauch |
| `G` | gcc | in Gebrauch |
| `Q` | QCC | in Gebrauch |
| `M` | Microware CC (nativ auf Q9/68k) | in Gebrauch (nur lokal, nie im Repo) |
| `X` | Microware XCC (Cross-Compiler, nur 68k) | in Gebrauch (nur lokal, nie im Repo) |

Beispiele: `ACA` = macOS ARM64 mit clang für macOS ARM64; `ACI` = macOS ARM64
mit clang für macOS Intel (Cross); `AQQ` = macOS ARM64 mit QCC für Q9/68k;
`QQQ` = QCC nativ auf Q9/68k; `LQV` = Linux x86_64 mit QCC für Q9/RISC-V.

**Es gibt nicht jede mögliche Kombination.** Eine Konfiguration existiert nur,
wenn sie in `qmake.conf` steht. Die Namen dort entstehen nach Bedarf.

### Zu ändernde Namen (Vorschlag)

| Heute | Neu | Grund |
|---|---|---|
| `R32` | `HGH` | Folgt dem Schema; `H` = Raspberry OS 32 Bit. |
| `LVR` | `LQV` | `R` war doppelt belegt (Raspberry und RISC-V); RISC-V bekommt `V`, der Compiler ist QCC. |

### Namen, die in `q9makefile`s benutzt werden

Acht davon standen nicht in `qmake.conf` und sind seit Version 0.21 eingetragen:
`ICI`, `IQQ`, `RQQ`, `AQP`, `LQP`, `WQP`, `PQP`, `QQP`. Die Werte der
x86-Ziele (`AQP`, `LQP`, `WQP`, `PQP`, `QQP`) sind aus den 68k-Profilen und den
`q9makefile`s abgeleitet und noch zu prüfen, vor allem Ausgabeordner und
Bibliotheken von `QQP`.

Vier Namen gehören bewusst **nicht** ins Repo, weil sie Werkzeuge von Microware
nutzen: `AXQ`, `LXQ`, `WXQ` (XCC) und `QMQ` (CC). Sie stehen als Beispiel mit
Platzhaltern in `Q9/SYS/qmake.local.conf.example` und werden lokal gepflegt (siehe 3.5).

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

**Offen:** Dafür muss qmake das Zusammensetzen, die Platzhalter und die
Gültigkeitsprüfung lernen. Das ist nicht ganz einfach und noch nicht umgesetzt.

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


## 3.5 Fremde Compiler: Wine und lokale Konfiguration (Entwurf)

Der Compiler `X` (Microware XCC) ist ein Windows-Programm (`xcc.exe`). Ob es
direkt oder über Wine läuft, soll die Konfiguration entscheiden, nicht der
Aufrufer. Jeder Host-Baustein legt dazu ein Vorsatz-Kommando `WINE_RUN` fest, und
der Compiler-Baustein setzt es vor den Aufruf:

```
[host: macOS ARM64]      WINE_RUN = arch -x86_64 wine    # x86-Programme über Rosetta
[host: macOS X86_64]     WINE_RUN = wine
[host: Linux X86_64]     WINE_RUN = wine
[host: Windows X86_64]   WINE_RUN =                      # leer: .exe läuft direkt

[target: XCC * *]        TARGET_CC = $(WINE_RUN) $(XCC_ROOT)/DOS/BIN/xcc.exe
```

Zwei Punkte:

1. **Pfade.** Wine erwartet für die Argumente Windows-Pfade (zum Beispiel
   `M:\...`). Das kann qmake nicht selbst umschreiben. Sauberer ist ein kleines
   Wrapper-Script `q9xcc` im SDK: Es erkennt den Host, schaltet bei Bedarf Wine
   vor und wandelt die Pfade um. `TARGET_CC` zeigt dann nur auf dieses Script.
   Heute gibt es dafür schon Umgebungsvariablen in `tools/target_env.sh` von
   Q9-QCC (`Q9_REF_WINE`, `Q9_REF_WINEPREFIX`, `Q9_REF_ARCH`, `Q9_REF_DRIVE`).
2. **Lokale Werte.** Werkzeuge von Microware kommen nie ins Repo. Der Ort von
   `xcc.exe` (`XCC_ROOT`), der Wine-Prefix und der Laufwerksbuchstabe sind
   lokale Werte. Dafür liest qmake nach der SDK-Konfiguration eine lokale Datei,
   zum Beispiel `~/.config/q9/qmake.local.conf`. In der Konfiguration im Repo
   stehen nur die Struktur und der Platzhalter `$(XCC_ROOT)`.

**Offen:** Die lokale Zusatzdatei und das Vorsatz-Kommando sind noch nicht in
qmake umgesetzt; das Wrapper-Script `q9xcc` ist noch nicht geschrieben.
