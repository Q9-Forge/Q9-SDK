# Q9-Forge coding rules

These rules apply to all Q9-Forge repositories and to everyone who writes
code for them, people and AI instances alike.

German version: [CODING_RULES_de.md](CODING_RULES_de.md)

## 1. File and function headers

- Every source file starts with a header in the style of `dir.c` from the
  Q9 tools: File, Description, Owner (`cla / afoe`), Version, the note
  "This file is part of the Q9-Forge repository. See https://github.com/Q9-Forge."
- The header holds an **Edition History** table: date (`YY-MM-DD`), version,
  description, initials. Every change adds a line and raises the version.
- Every function has a header: Function, Description, Parameter (type, name,
  meaning), Return.
- `//` comments are allowed.

Example:

```c
//-------------------------------------------------------------------------------------------------
// File:         example.c
//
// Description:  One or two sentences about what the file does.
// Owner:        cla / afoe
// Version:      0.10
//
// This file is part of the Q9-Forge repository. See https://github.com/Q9-Forge.
//
// Edition History
//---------+-----+--------------------------------------------------------------------------+------
// Date    | Ver.| Description                                                              | By
//---------+-----+--------------------------------------------------------------------------+------
// 26-11-25| 0.10| Initial version                                                          | cla
//---------+-----+--------------------------------------------------------------------------+------

//-------------------------------------------------------------------------------------------------
// Function:     example_open
// Description:  What the function does.
// Parameter:    const char *name                 path name
// Return:       uint32_t                         error number
//-------------------------------------------------------------------------------------------------
```

## 2. Language

- Code, comments and headers are written in **English**, short and factual.
- Every README exists twice: `README.md` (English) and `README_de.md`
  (German); the English one links to the German one.
- German text uses real umlauts (ä, ö, ü, ß). Exception: files that Q9 itself
  reads.

## 3. Names and copyright

- Our code must **never equal the original**: nothing is copied, no
  identifiers, structures or comments are taken over word for word.
- In code and comments the system is called "Q9-System". Product and vendor
  names of the original system, names of analysis tools and words such as
  "original" or "decompiled" do not appear.
- Service names in text: `Q$Name`, error names: `QErr$Name`. In code:
  `Q9_SVC_*`, `Q9_IO_*`, `Q9_ERR_*`.
- Numbers, offsets and structure layouts stay **binary compatible**; they are
  checked with `_Static_assert` against the interface headers.
- Disassembly or decompilation of existing binaries is used only when we are
  stuck otherwise, and it is never quoted.

## 4. Code

- No magic numbers: error numbers, status codes, register values, offsets and sizes are
  named constants with a comment, or fields of a structure. Plain numbers are fine for bit
  splitting (`& 0xFF`, `>> 8`), for counting and in translation tables whose rows are
  commented.
- Offsets into records are names or structure fields, never `ptr + 0x14`.
- Build with all warnings as errors (`-Wall -Wextra -Werror` or the
  equivalent of the compiler used).
- Data types for code that runs on more than one CPU (68k, x86, ARM64):
  - A value whose size is fixed outside the program has a type of fixed width. This covers
    disk and module formats, partition tables, protocols, and kernel and system structures.
  - New code uses the `<stdint.h>` names (`uint8_t`, `int16_t`, `uint32_t`, `uint64_t` …),
    which clang and QCC share. System interfaces keep their fixed names from `types.h`
    (`u_int32`, `int32` …).
  - Sizes and counts in memory are `size_t`. An integer that holds a pointer is `intptr_t` or
    `uintptr_t`.
  - `long` and `unsigned long` are not used at all, neither for data nor inside the program.
    They have 32 bits on 68k and x86 and 64 bits on ARM64 (LP64). Use `int32_t` or `int64_t`
    instead. The only exception is a library interface that prescribes `long` (`ftell`,
    `strtol` …); its value is converted to a fixed-width type right away.
  - A value with a fixed range gets a fixed-width type also inside the program, for example
    counters, offsets and bit masks.
  - `int` stays allowed for loop counters, small values and return codes. It has 32 bits on
    all three CPUs, and library functions such as `printf` expect it.
  - Fixed-width values are printed with the `<inttypes.h>` macros (`PRIu32` …) or with a
    cast to the type the format expects.
- A structure that defines an external format (on disk, in a module, on the wire, between
  kernel and user code) also fixes its layout. Fixed-width members alone do not guarantee the
  same layout on every CPU and compiler:
  - The comment of the structure states the byte order of the format (big-endian or
    little-endian). Code on a CPU with the other byte order converts every field explicitly.
  - Every member sits at an offset that is a multiple of its own size. A field that the format
    places elsewhere is a byte array and is read and written with helper functions.
  - Every gap is an explicit padding field (`pad0`, `pad1` …), also at the end of the
    structure, so that no compiler has to insert padding. Compiler-specific packing
    (`#pragma pack`, `__attribute__((packed))`) is not used.
  - The size of the structure and the offset of every field are checked with
    `_Static_assert`, `sizeof` and `offsetof`.
- x86 modules: no global variables (all mutable state lives in the static
  storage of the module), position-independent code only; the build stops
  when it finds absolute relocations or GOT entries.

## 5. Workflow

- Every piece of work goes on a feature branch and comes in through a pull
  request; pull requests are not stacked on top of each other.
- Commit and push early, after every step.
- Do not touch other people's branches.
- The 68k kernel is read-only for now.

## 6. Comment check before every pull request

Search comments and texts for:

- references to the origin: "original", "copied", "taken from",
  "decompiled", "disassembled", names of the original system, its vendor or
  analysis tools, addresses from existing binaries;
- careless or derogatory words: "hack", "magic", "no idea", "probably
  works", "stolen", "ugly";
- German left in code comments, and comments that no longer match the code.

Fix every hit before the pull request is opened.
