# Q9-Forge – Regeln fürs Code-Schreiben

Diese Regeln gelten für alle Q9-Forge-Repos und für alle, die Code dafür
schreiben – Menschen wie KI-Instanzen.

Englische Fassung: [CODING_RULES.md](CODING_RULES.md)

## 1. Datei- und Funktionsköpfe

- Jede Quelldatei beginnt mit einem Kopf im Stil von `dir.c` aus den
  Q9-Tools: File, Description, Owner (`cla / afoe`), Version, der Hinweis
  „This file is part of the Q9-Forge repository. See https://github.com/Q9-Forge.“
- Der Kopf enthält eine **Edition History** als Tabelle: Datum (`JJ-MM-TT`),
  Version, Beschreibung, Kürzel. Jede Änderung ergänzt eine Zeile und zählt
  die Version hoch.
- Jede Funktion hat einen Kopf: Function, Description, Parameter (Typ, Name,
  Bedeutung), Return.
- `//`-Kommentare sind erlaubt.

Ein Beispiel steht in der englischen Fassung.

## 2. Sprache

- Code, Kommentare und Köpfe sind **englisch**, kurz und sachlich.
- Jede README gibt es doppelt: `README.md` (englisch) und `README_de.md`
  (deutsch); die englische verweist auf die deutsche.
- Deutsche Texte mit echten Umlauten (ä, ö, ü, ß). Ausnahme: Dateien, die Q9
  selbst liest.

## 3. Namen und Urheberrecht

- Unser Code darf dem Original **nie gleichen**: nichts abschreiben, keine
  Bezeichner, Strukturen oder Kommentare wörtlich übernehmen.
- In Code und Kommentaren heißt das System „Q9-System“. Produkt- und
  Herstellernamen des Originalsystems, Namen von Analysewerkzeugen und Wörter
  wie „original“ oder „decompiled“ kommen nicht vor.
- Dienstnamen im Text: `Q$Name`, Fehlernamen: `QErr$Name`. Im Code:
  `Q9_SVC_*`, `Q9_IO_*`, `Q9_ERR_*`.
- Nummern, Offsets und Strukturen bleiben **binär kompatibel**; sie werden mit
  `_Static_assert` gegen die Schnittstellen-Header geprüft.
- Rückübersetzung (Disassemblieren, Dekompilieren) vorhandener Binärdateien
  nur, wenn wir sonst nicht weiterkommen, und nie zitieren.

## 4. Code

- Keine magischen Zahlen: Fehlernummern, Statuscodes, Registerwerte, Offsets und Größen
  sind benannte Konstanten mit Kommentar oder Strukturfelder. Nackte Zahlen sind in Ordnung
  beim Zerlegen von Bits (`& 0xFF`, `>> 8`), beim Zählen und in Umsetzungstabellen mit
  kommentierten Zeilen.
- Offsets in Datensätze sind Namen oder Strukturfelder, nie `ptr + 0x14`.
- Bauen mit Warnungen als Fehler (`-Wall -Wextra -Werror` oder die
  Entsprechung des jeweiligen Compilers).
- Datentypen in Code, der auf mehr als einer CPU läuft (68k, x86, ARM64):
  - Ein Wert, dessen Größe außerhalb des Programms festliegt, hat einen Typ fester Breite.
    Das gilt für Platten- und Modulformate, Partitionstabellen, Protokolle sowie Kernel- und
    Systemstrukturen.
  - Neuer Code verwendet die Namen aus `<stdint.h>` (`uint8_t`, `int16_t`, `uint32_t`,
    `uint64_t` …), die clang und QCC gemeinsam haben. Systemschnittstellen behalten ihre festen
    Namen aus `types.h` (`u_int32`, `int32` …).
  - Größen und Zählungen im Speicher sind `size_t`. Eine Ganzzahl, die einen Zeiger aufnimmt,
    ist `intptr_t` oder `uintptr_t`.
  - `long` und `unsigned long` werden gar nicht verwendet, weder für Daten noch im Programm.
    Sie haben auf 68k und x86 32 Bit, auf ARM64 64 Bit (LP64). Stattdessen `int32_t` oder
    `int64_t`. Einzige Ausnahme ist eine Bibliotheksschnittstelle, die `long` vorschreibt
    (`ftell`, `strtol` …); ihr Wert wird sofort in einen Typ fester Breite umgewandelt.
  - Ein Wert mit festem Wertebereich bekommt auch im Programm einen Typ fester Breite, zum
    Beispiel Zähler, Offsets und Bitmasken.
  - `int` bleibt erlaubt für Schleifenzähler, kleine Werte und Rückgabecodes. Es hat auf allen
    drei CPUs 32 Bit, und Bibliotheksfunktionen wie `printf` erwarten es.
  - Werte fester Breite werden mit den Makros aus `<inttypes.h>` (`PRIu32` …) ausgegeben oder
    mit einer Umwandlung in den Typ, den das Format erwartet.
- Eine Struktur, die ein externes Format festlegt (auf Platte, im Modul, in der Übertragung,
  zwischen Kernel und Benutzercode), legt auch ihr Layout fest. Felder fester Breite allein
  garantieren noch kein gleiches Layout auf jeder CPU und mit jedem Compiler:
  - Der Kommentar der Struktur nennt die Byte-Reihenfolge des Formats (Big-Endian oder
    Little-Endian). Code auf einer CPU mit der anderen Byte-Reihenfolge wandelt jedes Feld
    ausdrücklich um.
  - Jedes Feld liegt auf einem Offset, der ein Vielfaches seiner eigenen Größe ist. Ein Feld,
    das das Format anders platziert, ist ein Byte-Feld und wird mit Hilfsfunktionen gelesen und
    geschrieben.
  - Jede Lücke ist ein ausdrückliches Füllfeld (`pad0`, `pad1` …), auch am Ende der Struktur,
    sodass kein Compiler selbst auffüllen muss. Compilerspezifisches Packen (`#pragma pack`,
    `__attribute__((packed))`) wird nicht verwendet.
  - Die Größe der Struktur und der Offset jedes Feldes werden mit `_Static_assert`, `sizeof`
    und `offsetof` geprüft.
- x86-Module: keine globalen Variablen (veränderliche Daten nur im statischen
  Speicher des Moduls), nur verschiebbarer Code; der Build bricht ab, wenn er
  absolute Relokationen oder GOT-Einträge findet.

## 5. Arbeitsweise

- Jede Arbeit läuft in einem Feature-Branch und kommt per Pull Request rein;
  Pull Requests werden nicht aufeinander gestapelt.
- Früh committen und pushen, nach jedem Schritt.
- Fremde Branches nicht anfassen.
- Der 68k-Kernel ist vorerst nur zum Lesen.

## 6. Kommentarprüfung vor jedem Pull Request

Kommentare und Texte durchsuchen nach:

- Verweisen auf die Herkunft: „original“, „copied“, „taken from“,
  „decompiled“, „disassembled“, Namen des Originalsystems, seines Herstellers
  oder von Analysewerkzeugen, Adressen aus vorhandenen Binärdateien;
- Unsicherem oder Abwertendem: „hack“, „magic“, „no idea“, „probably works“,
  „stolen“, „ugly“;
- deutschen Resten in Code-Kommentaren und Kommentaren, die nicht mehr zum
  Code passen.

Jeden Treffer vor dem Pull Request beheben.
