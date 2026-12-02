# 3 Building with qmake – configuration

German version (detailed): [03_building_qmake_de.md](03_building_qmake_de.md)

Status: draft. Letters marked "proposal" are not decided yet.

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
| `H` | Raspberry OS 32 bit (proposal, today `R32`) | `LINUX_ARM32` |
| `Q` | Q9 on 68k | `Q9_68K` |
| `P` | Q9 on x86 | `Q9_X86` |
| `M` | Q9 on ARM64 (proposal) | `Q9_ARM64` |
| `V` | Q9 on RISC-V (proposal) | `Q9_RISCV` |

Compiler (position 2): `C` clang, `G` gcc, `Q` QCC, `M` Microware CC and `X`
Microware XCC (the last two local only, never in the repository).

Examples: `ACA`, `ACI` (macOS ARM64 clang for Intel), `AQQ` (QCC for Q9/68k),
`QQQ` (native on Q9/68k), `LQV` (Linux, QCC for Q9/RISC-V). A configuration
exists only when it is listed in `qmake.conf`.

Proposed renames: `R32` -> `HGH`, `LVR` -> `LQV`. Since 0.21 `qmake.conf` also holds
`ICI IQQ RQQ AQP LQP WQP PQP QQP`. `AXQ LXQ WXQ QMQ` (Microware XCC/CC) stay out of
the repository; see `Q9/SYS/qmake.local.conf.example`.

## Planned structure (draft)

Instead of repeating all values per section, the configuration is composed:
`[host: macOS ARM64]` (OS and CPU of the build machine) and
`[target: QCC Q9 68K]` (compiler, OS, CPU). A target has three levels
(`[target: QCC * *]` compiler, `[target: * Q9 68K]` platform,
`[target: MWCC Q9 68K]` pair); the most specific wins, equally specific
conflicts are an error. Only valid combinations or those with special needs are
written down. The three-letter names remain as short names. Not implemented:
qmake must learn composition, wildcards and the validity check.

## Environment (draft)

`q9env.sh` (and a Windows counterpart) in the SDK root sets `Q9SDK` (from its
own location), `PATH` (`DEVTOOLS/<system>/BIN`), `Q9_HOST` and `Q9_HOSTDIR`;
`q9env.sh AQQ` also sets `Q9_CONFIG` and checks that the first letter matches
the detected host.


## Foreign compilers: Wine and local configuration (draft)

Compiler `X` (Microware XCC) is a Windows program. Whether it runs directly or
through Wine is decided by the configuration: each host block defines a prefix
command `WINE_RUN` (`arch -x86_64 wine` on macOS ARM64, `wine` on macOS Intel and
Linux x86_64, empty on Windows) and the compiler block puts it in front of the
call: `TARGET_CC = $(WINE_RUN) $(XCC_ROOT)/DOS/BIN/xcc.exe`. Wine needs Windows
paths for arguments, so a small wrapper script `q9xcc` should do the path
conversion. Microware tools never enter the repository: their location
(`XCC_ROOT`), the Wine prefix and the drive letter live in a local file that
qmake reads after the SDK configuration, for example
`~/.config/q9/qmake.local.conf`. Not implemented yet.
