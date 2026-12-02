# 3 Building with qmake – configuration

German version (detailed): [03_building_qmake_de.md](03_building_qmake_de.md)

Status: draft; the letters in the tables are decided.

## Where qmake looks for its configuration

First file found wins: `-C DIR/qmake.conf`; `$Q9SDK/Q9/SYS/qmake.conf`
(default, beats the `TOOLCHAIN_FILE` of a project); on macOS the older
`$Q9SDK/macOS/<arch>/SYS/qmake.conf`; the `TOOLCHAIN_FILE` of the project; for
target builds `$Q9SDK/Q9/<TARGET_ARCH>/SYS/qmake.conf`. On Q9 itself:
`/dd/SYS/qmake.conf`. `qmake -vv` prints the file it loaded.

## Configuration name

`<system><compiler><target>`: the system the build runs on, the compiler, and
the system the result runs on. One system table serves positions 1 and 3; each
letter is used once and never reused.

| Letter | System | `DEVTOOLS/` folder |
|---|---|---|
| `A` | macOS Apple Silicon | `MACOS_ARM64` |
| `I` | macOS Intel | `MACOS_X86_64` |
| `W` | Windows 11 | `WINDOWS_X86_64` |
| `L` | Linux Debian x86_64 | `LINUX_X86_64` |
| `R` | Raspberry OS 64 bit | `LINUX_ARM64` |
| `H` | Raspberry OS 32 bit (formerly `R32`) | `LINUX_ARM32` |
| `Q` | Q9 on 68k | `Q9_68K` |
| `P` | Q9 on x86 | `Q9_X86` |
| `M` | Q9 on ARM64 (no configuration yet) | `Q9_ARM64` |
| `V` | Q9 on RISC-V (`LQV`) | `Q9_RISCV` |

Compiler (position 2): `C` clang, `G` gcc, `Q` QCC, `M` native compiler on Q9/68k, `X` cross
compiler (68k only).

Examples: `ACA`, `ACI` (macOS ARM64 clang for Intel), `AQQ` (QCC for Q9/68k),
`QQQ` (native on Q9/68k), `LQV` (Linux, QCC for Q9/RISC-V). A configuration
exists only when it is listed in `qmake.conf`.

Renamed since 0.23: `R32` -> `HGH`, `LVR` -> `LQV`. Since 0.22 `qmake.conf` also holds the
configurations used by the `q9makefile`s that were missing before (`ICI IQQ RQQ AQP LQP WQP
PQP QQP AXQ LXQ WXQ QMQ`).

## Planned structure (draft)

Instead of repeating all values per section, the configuration is composed:
`[host: macOS ARM64]` (OS and CPU of the build machine) and
`[target: QCC Q9 68K]` (compiler, OS, CPU). A target has three levels
(`[target: QCC * *]` compiler, `[target: * Q9 68K]` platform,
`[target: MWCC Q9 68K]` pair); the most specific wins, equally specific
conflicts are an error. Only valid combinations or those with special needs are
written down. The three-letter names remain as short names. Implemented in qmake 0.21
(Q9-QCC): the letters pick host, compiler and target from `[letters: system]` and
`[letters: compiler]`, qmake loads the matching `[host: OS CPU]` and
`[target: COMPILER OS CPU]` blocks from general to specific, and a section named like the
configuration (`[AQQ]`) still takes precedence. `qmake -P NAME --dump-config` prints the
resulting values. `toolchains/qmake.blocks.conf` (Q9-QCC) holds 20 of the 23 configurations as
blocks with the same values as `qmake.conf`; `Q9/SYS/qmake.conf` stays the explicit file for now.

## Environment (draft)

`q9env.sh` (and a Windows counterpart) in the SDK root sets `Q9SDK` (from its
own location), `PATH` (`DEVTOOLS/<system>/BIN`), `Q9_HOST` and `Q9_HOSTDIR`;
`q9env.sh AQQ` also sets `Q9_CONFIG` and checks that the first letter matches
the detected host.


## Cross compiler: Wine and environment (draft)

Each profile of the cross compiler (`X`) puts a prefix command `WINE_RUN` in front of
the call (`arch -x86_64 wine` on macOS ARM64, `wine` on Linux, empty on Windows). The
program and its directories come from the environment: `EXT_CC`, `EXT_DEFS`,
`EXT_LIBS`. Wine needs Windows paths, so a small wrapper script should do the
conversion (not written yet). `q9env.sh` should set the variables from a local file.
