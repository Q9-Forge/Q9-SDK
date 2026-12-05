# Q9-Forge-Arbeitsplan

Gemeinsamer Plan für alle Q9-Forge-Repositories und CPUs (68k, x86, ARM64): was vereinbart ist,
was in welcher Reihenfolge gemacht wird, wer es macht und was noch offen ist. Mit jedem Pull
Request, der den Stand ändert, nachziehen.

English version: [WORKPLAN.md](WORKPLAN.md)

Stand: 05.12.2026

## 1. Reihenfolge

| # | Vorhaben | CPU | Stand |
|---|---|---|---|
| A | QCC auf LP64/AAPCS64 (Abschnitt 4) | ARM64 | begonnen: Regeln und Abnahmetest fertig |
| B | Speicherbedarf der 68k-Werkzeuge (Abschnitt 5) | 68k | geplant, Q9-QCC `docs/PLAN_MEMORY_68K_de.md` |
| C | Eine Aufrufkonvention auf 68k (Abschnitt 6) | 68k | geplant, Q9-QCC `docs/PLAN_REGISTER_ABI_de.md` |

Gleichzeitig auf ARM64, federführend Boisy: gemeinsame Kernel-Basis, danach Semantik der
Modul-Links (Abschnitt 3).

## 2. Vereinbart

| Thema | Vereinbarung |
|---|---|
| Typen und Layout | [CODING_RULES_de.md](CODING_RULES_de.md) Abschnitt 4: kein `long` in Code für mehr als eine CPU, Typen fester Breite, Layout-Regeln für externe Formate (Q9SDK #17, #18). |
| Bibliotheken | Die Bibliotheken bleiben kompatibel zum Referenzsystem. |
| ARM64-Datenmodell | LP64 und AAPCS64 für QCC, wie bei clang. Abnahmetest: gemischte Aufrufe zwischen QCC- und clang-Code. |
| ARM64 private Daten | x28 hält die Basis der privaten Daten und bleibt Teil der Vereinbarung. |
| ARM64-Modulformat | `Q9-OS/kernel/kernel_arm64/MODULE_FORMAT.md` und `ABI.md` sind die Referenz für `m_idata`/`m_idref`. Beide werden mit Loader und Linkern abgeglichen; jede Abweichung wird ausdrücklich geklärt. |
| ARM64-Bibliothek | Sobald die ARM64-Bibliothek mit clang baut und die Kompatibilitätstests besteht, linken auch die clang-Tools gegen sie. Die Port-Laufzeit (`Q9-Tools/ports/arm64`) bleibt während des Übergangs lauffähig und fällt Tool für Tool weg. Ziel: eine Q9-Quellschnittstelle für beide Compiler. |
| Modul-Links beim Exit | Exit wie im Referenzsystem: Das Prozessende gibt explizite Links nicht frei. Auf ARM64 geändert erst, wenn die gemeinsame Kernel-Basis steht. |
| 68k-Aufrufkonvention | QCC übersetzt jede Funktion mit der Registerkonvention des Referenzsystems, wie der Referenz-C-Compiler; die Adapter der Bibliothek fallen dann weg. |
| Große Vorhaben | Ein langer Feature-Zweig pro Vorhaben, oft pushen, mergen erst, wenn das Vorhaben fertig und getestet ist. |

## 3. ARM64 gemeinsam mit Boisy

### Wer macht was

| Bereich | Zuständig |
|---|---|
| Kernel: Link-Zählung, Exit-Semantik im Kernel | Boisy |
| Bibliothek, Linker (`qlarm64`), Laden der Module, Tests | Andreas / Ada |
| QCC LP64/AAPCS64 | Andreas / Ada |
| Zusammenführung der beiden Kernel-Branches | offen (Frage 2) |

Mit Boisy vereinbarte Reihenfolge: 1. gemeinsame Kernel-Basis, 2. ABI von Compiler und
Bibliothek, 3. Semantik der Modul-Links, danach Manager und Treiber. Netzwerk ist noch nicht
entschieden.

### Boisys Branches (noch nicht in `main`)

- `DrPitre/Q9-OS` `work/pi400-native` auf `60d12c6`: gemeinsamer relozierbarer Kernel und
  Speicherbereiche vom Loader (`89507ad`; QEMU 128 MiB, untere 16 MiB reserviert, etwa 112 MiB
  für den Allocator; der Pi-Loader liefert eigene Bereiche), Start über q9boot unter QEMU,
  Befehle auf der Platte, Pi-Boot von SD/FAT32, Framebuffer, USB-Tastatur, interaktiver
  Debugger für Benutzerprozesse (unter QEMU mit Hardware-Breakpoints und Einzelschritt
  getestet, noch nicht auf einem echten Pi).
- `DrPitre/Q9-Tools` `codex/pi400-tools`: die Tools-Seite.
- Beim Zusammenführen aus `main` erhalten: Q9-OS #70 (16-MiB-Allocator-Bereich und
  Moduldaten-Grenze), #71 (Moduldateien bis 2 MiB), #72 (FP/SIMD für Benutzercode; mit den
  Debugger-Pfaden für Exception-Rückkehr und Einzelschritt abstimmen), #73 (DHF), #74 (mehrere
  entfernte Laufwerke).

### Offene Fragen

1. Zugriff auf `DrPitre/Q9-OS` und `DrPitre/Q9-Tools`: Am 05.12.2026 meldet GitHub für Q9-Forge
   „not found“. Collaborator-Zugang oder ein Pull Request gegen `Q9-Forge/Q9-OS`.
2. Wer rebased den Kernel-Branch auf `main`? Vorschlag: Boisy, weil #72 seine Debugger-Pfade
   berührt; wir testen mit dem nativen Compiler-Image, DHF und DriveWire.
3. „Link/Load“ heißt für uns der Linker `qlarm64` und die Tests; den Kernel-Loader ändern wir
   nur in abgestimmten Pull Requests. Noch zu bestätigen.
4. Nach der Zusammenführung müssen `flux-q9-arm64` und `DIST/ARM64/Pi400/q9boot.elf` die
   Speicherbereiche liefern, die der neue Kernel erwartet.
5. Kernel-Packager (`shared_module.build_shared`), gefunden vom ABI-Test:
   - clang-Code ohne `-mgeneral-regs-only` erzeugt 128-Bit-Ladebefehle für Konstanten
     (`R_AARCH64_LDST128_ABS_LO12_NC`, 299), die der Packager ablehnt;
   - externe Daten und Funktionen, deren Adresse genommen wird, brauchen `hidden`-Sichtbarkeit,
     sonst benutzt clang die GOT.
6. Ist eine 64-Bit-Version des Referenzsystems bekannt? (gefragt am 04.12.2026, noch keine
   Antwort)

## 4. Vorhaben A: QCC auf LP64/AAPCS64 (ARM64)

Maßstab: `Q9-QCC/Q9-BACKEND-ARM64/tests/abi_mixed/run_abi_mixed.py` (Q9-QCC #58);
05.12.2026: 5 von 38 Fällen bestehen. Fertig, wenn alle bestehen.

| Schritt | Inhalt | KNOWN_BUGS | Testfälle |
|---|---|---|---|
| 1 | `long` = 8 Byte, Alignment und Tail-Padding von Strukturen | 24, 27 | Layout-Fälle, `add_long`, `stack_args`, `s3_array` |
| 2 | `long long` und `double` in Registern statt über Globals | 27, 32 | `add_ll`, `div_double`, `mixed_fp`, `call_*` |
| 3 | schmale Parameter erweitert die aufgerufene Funktion; `char`/`short` mit und ohne Vorzeichen im IR | 15, 36 | `narrow_args` |
| 4 | Strukturen als Wert (Register, x8, Kopien), Struktur-Zuweisung | 22 | `swap_pair`, `add_two`, `inc_big`, `scale_point` |
| 5 | variadische Aufrufe nach AAPCS64 | 33 | `var_*`, `call_var_*` |
| 6 | initialisierte Zeiger: Zeichenketten, Adresskonstanten | 34, 35 | `private_data`, `idref_data` |
| 7 | Bibliothek (`Q9-QCLIB/arm64`) und natives Compiler-Image neu bauen | | `qemu_arm64_test.py` |
| 8 | clang-Tools linken gegen die Bibliothek; Port-Laufzeit fällt weg | | je Tool |

Schritt 3 ändert das IR und damit alle Backends; mit Vorhaben C abstimmen.

## 5. Vorhaben B: Speicherbedarf der 68k-Werkzeuge

Plan: Q9-QCC `docs/PLAN_MEMORY_68K_de.md`. Datenspeicher beim Start heute: `qr68k` 42,1 MB
(läuft auf dem 16-MB-Q9 nicht), `qir68k` 10,8 MB, `ql68k` 7,6 MB, `qcpp` 4,1 MB.

- Puffer, die nur über Positionen angesprochen werden, wachsen mit `realloc` (`qr68k`
  Code/Daten, `ql68k` Ein- und Ausgabe, `qcpp` Quelltext).
- Wo Zeiger in einen Puffer zeigen, eine Arena aus festen Blöcken (`qir68k`: `Instr.args` zeigen
  in den Textpool).
- `qir68k` streamt zusätzlich funktionsweise wie das ARM64-Backend (Q9-QCC `972d090`).
- Der Stack bleibt fest (Modulkopf, `-M=`); messen und Überlauf melden.

Prüfen: gleiche Ausgaben der Toolchain (Selbstbau, PARSEC, Golden-Tests). Ziel: `qr68k` und die
ganze Kette laufen auf dem Q9.

## 6. Vorhaben C: eine Aufrufkonvention auf 68k

Plan: Q9-QCC `docs/PLAN_REGISTER_ABI_de.md`, acht Schritte; Schritt 1 vermisst den
Referenz-Compiler. Danach fallen `adapters.list`, die `adp_*.a`-Dateien, ihr Generator und die
handgeschriebenen Hüllen (`file.a`, `printf.a`) weg. Bis dahin keine weitere Arbeit an den
Adaptern.

Entscheidungen vor dem Start: `tc_`-Präfix weg?; `static`-Funktionen genauso?; wie lange ein
Rückfallmodus?; x86 später angleichen?

## 7. Kleinere offene Punkte

1. **Zeilenenden in Dateien** (Entscheidung): Die Bibliothek setzt `\n` nur am Terminal in CR
   um; Dateien behalten LF. Entweder setzt die Bibliothek auch in Dateien um, oder die Tools
   schreiben `\015`.
2. Lücken der C-Bibliothek: `assert.h`; `_os_setcrc`, `_os_gs_fdaddr`, `_os_getime`;
   `sethostname` (Tool `hostname`).
3. Netzwerk: Phase D (Konfigurations-Datenbank) zurückgestellt, eventuell Dateien unter `/etc`
   statt Datenmodul; Phase E RPC-Client (`clnt_*`, `pmap_*`, 16 Funktionen) offen, blockiert
   9 Tools.
4. Tools noch rot oder gelb (siehe `Q9-Tools/STATUS_de.md`): `events`, `mdir`/`devs`/`procs`,
   `mbr`, `ident`, MEDIA-Tools ohne `-?`.
5. Start- und Funktionstest aller Tools als festes Skript ins Repository.
6. ARM64-Tools für das native Image: am 04.12.2026 23 von 85 mit QCC gebaut; es fehlen
   Netzwerk-Bibliotheken und `_os_*`-Aufrufe.

## 8. Hinweise

- ARM64-Werkzeuge mit `--stack 64K` bauen; ein Stack-Überlauf fällt sonst nicht auf.
- `Q9-OS/kernel/kernel_arm64` baut Befehlsmodule mit `-mgeneral-regs-only`; Code mit
  Gleitkomma braucht eigene Flags (siehe ABI-Test).
- Fehler bei Byte-Reihenfolge und Byte-/Wortzugriffen zeigt nur echter 68k; die ARM64- und
  Host-Pfade können sie nicht zeigen.
