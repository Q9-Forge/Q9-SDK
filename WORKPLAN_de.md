# Q9-Forge-Arbeitsliste

Anstehende Arbeiten für alle Repositories. Erledigt: ⬜ durch ✅ ersetzen.

English version: [WORKPLAN.md](WORKPLAN.md)

## Regeln

| ✓ | Aufgabe | Wer | PR |
|:-:|---|---|---|
| ✅ | Typen fester Breite in CODING_RULES | Ada | Q9SDK #17 |
| ✅ | Kein `long`, Layout-Regeln für externe Formate | Ada | Q9SDK #18 |

## ARM64: gemeinsam mit Boisy

| ✓ | Aufgabe | Wer | PR |
|:-:|---|---|---|
| ⬜ | Antwort-Mail an Boisy | Andreas |  |
| ⬜ | Zugriff auf `DrPitre/Q9-OS` und `DrPitre/Q9-Tools` geben | Boisy |  |
| ⬜ | Kernel-Branch `work/pi400-native` auf `main` bringen (#70–#74 erhalten) | Boisy |  |
| ⬜ | Kernel: Link-Zählung | Boisy |  |
| ⬜ | Kernel: Exit gibt explizite Links nicht frei (nach gemeinsamer Basis) | Boisy |  |
| ⬜ | Packager: 128-Bit-Ladebefehle (Reloc 299) zulassen | Boisy |  |
| ⬜ | `MODULE_FORMAT.md`/`ABI.md` mit Loader und Linkern abgleichen | Ada |  |
| ⬜ | Q9-Flux und `q9boot.elf` liefern Speicherbereiche für den neuen Kernel | Ada |  |

## ARM64: QCC auf LP64/AAPCS64

| ✓ | Aufgabe | Wer | PR |
|:-:|---|---|---|
| ✅ | Gemischter ABI-Test QCC/clang (Ausgangsstand 5 von 38) | Ada | Q9-QCC #58 |
| ⬜ | `long` = 8 Byte, Struktur-Layout (Bugs 24, 27) | Ada |  |
| ⬜ | `long long`/`double` in Registern (Bugs 27, 32) | Ada |  |
| ⬜ | Schmale Parameter erweitern, `char`/`short` mit Vorzeichen (Bugs 15, 36) | Ada |  |
| ⬜ | Strukturen als Wert (Bug 22) | Ada |  |
| ⬜ | Variadische Aufrufe (Bug 33) | Ada |  |
| ⬜ | Initialisierte Zeiger (Bugs 34, 35) | Ada |  |
| ⬜ | Bibliothek und natives Compiler-Image neu bauen | Ada |  |
| ⬜ | clang-Tools gegen die Bibliothek linken, Port-Laufzeit entfernen | Ada / Boisy |  |

## 68k

| ✓ | Aufgabe | Wer | PR |
|:-:|---|---|---|
| ⬜ | Speicherbedarf der Werkzeuge (`qr68k` 42 MB → läuft auf Q9) | Ada |  |
| ⬜ | Offene Fragen zur Aufrufkonvention entscheiden (`tc_`-Präfix, `static`, Rückfallmodus) | Andreas |  |
| ⬜ | Eine Aufrufkonvention, Adapter entfernen | Ada |  |

## Kleineres

| ✓ | Aufgabe | Wer | PR |
|:-:|---|---|---|
| ⬜ | Zeilenenden in Dateien: LF oder CR entscheiden | Andreas |  |
| ⬜ | C-Bibliothek: `assert.h`, `_os_setcrc`, `_os_gs_fdaddr`, `_os_getime`, `sethostname` | Ada |  |
| ⬜ | Netzwerk: RPC-Client (Phase E) | Ada |  |
| ⬜ | Tools rot/gelb: `events`, `mdir`/`devs`/`procs`, `mbr`, `ident`, MEDIA `-?` | Ada |  |
| ⬜ | Start- und Funktionstest aller Tools als Skript ins Repo | Ada |  |
