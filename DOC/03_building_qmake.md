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

## Setting up the environment

`q9env.sh` (macOS, Linux) and `q9env.ps1` (Windows PowerShell) in the SDK root set up the
environment of the current shell; several SDK trees can be used side by side and no
administrator rights are needed.

```
. ./q9env.sh            # sets Q9SDK, PATH, Q9_HOST, Q9_HOSTDIR
. ./q9env.sh AQQ        # also Q9_CONFIG=AQQ (the first letter must match the host)
. ./q9env.sh --list     # configurations of Q9/SYS/qmake.conf that start on this machine
.\q9env.ps1 -Config WQQ # on Windows
```

`Q9SDK` comes from the place of the script. The system is detected with `uname` (macOS ARM64
`A`, macOS Intel `I`, Linux x86_64 `L`, Linux ARM64 `R`, Linux 32 bit `H`, Windows `W`) and gives
`Q9_HOST` and `Q9_HOSTDIR`. `PATH` gets `DEVTOOLS/<system>/BIN`, where `qmake` puts the
programs that run on this machine (`HOST_OUTPUT_DIR`). Compiler and target letters cannot be detected; they come with the
configuration. Settings of one machine live in `~/.config/q9/env.sh` (Windows:
`%USERPROFILE%\.config\q9\env.ps1`, not in any repository; `Q9_LOCAL_ENV` selects another
file). Test: `tests/q9env_test.sh`.

## Cross compiler: Wine and environment

The cross compiler (`X`) is a Windows program. `q9xcc` (Q9-QCC, `tools/`) starts it on macOS and
Linux through `wine cmd /c` with the program folder first in `PATH` and converts the paths: an
absolute Unix path below `EXT_ROOT` becomes `<EXT_DRIVE>:\...`, any other absolute path
`Z:\...`, relative paths get backslashes; on macOS ARM64 `arch -x86_64` goes in front of Wine.
On Windows the program runs directly. `qmake.conf` uses `q9xcc` as `TARGET_CC` of `AXQ` and
`LXQ`. The locations (`EXT_CC`, `EXT_DEFS`, `EXT_LIBS`, `EXT_ROOT`, `EXT_DRIVE`, `WINE`,
`WINEPREFIX`) are in the local file. `Q9XCC_DRYRUN=1` prints the command; `tools/q9xcc_test.sh`
checks it.
