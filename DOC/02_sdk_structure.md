# 2 Q9 SDK structure

German version (detailed): [02_sdk_structure_de.md](02_sdk_structure_de.md)

Status: agreed draft; the repositories are not rebuilt yet.

## Tree

```
Q9SDK/                          root, known through the environment variable Q9SDK
├── DOC/                        this manual
├── SRC/                        all regular sources
│   ├── KERNEL/                 KERNEL_COMMON/ KERNEL_68K/ KERNEL_X86/
│   ├── IOMAN/                  IOMAN_COMMON/  IOMAN_68K/  IOMAN_X86/
│   ├── MANAGER/                file managers: RBF/ SCF/ PIPE/ NULL/
│   ├── DRIVER/                 drivers by file manager: RBF/QATA/, SCF/16450/ …
│   ├── QBOOT/                  boot code: QBOOT_COMMON/ QBOOT_68K/ HAL/ DRIVER/
│   ├── TOOLS/                  Q9 programs for the target
│   └── QCC/                    compiler
├── Q9/                         everything for the target system
│   ├── DEFS/ SYS/ ETC/ LIB/    common to all CPUs
│   ├── SRC/                    special sources only (board-specific chips, descriptors)
│   ├── 68K/                    CPU family; X86/ has the same layout
│   │   ├── CMDS/ CMDS/BOOTOBJS/  CMDS_BY/<config>/
│   │   ├── DEFS/ SYS/ LIB/ ASSETS/
│   │   └── PORTS/<cpu type>/<board>/   e.g. PORTS/68030/CB030/
│   └── X86/
└── DEVTOOLS/<system>/          host tools: BIN/ (hosts) or CMDS/ (Q9), DEFS/ LIB/ ETC/
                                MACOS_ARM64 MACOS_X86_64 WINDOWS_X86_64 LINUX_X86_64
                                LINUX_ARM64 Q9_68K Q9_X86
```

## Rules

1. Nothing is copied to be found: tools use `$Q9SDK` and the target CPU
   (`Q9/<CPU>/DEFS`, then `Q9/DEFS`; same for LIB).
2. A file name exists only once across the levels that are merged. A
   variant for a CPU type gets a new name and its header names the file
   that must not be included with it.
3. The image build merges common + CPU directory into `/dd/CMDS`,
   `/dd/SYS`, `/dd/DEFS`, `/dd/LIB`, `/dd/ETC`; a duplicate name stops it.
   DEFS, LIB and `qmake.conf` go into development images only.
4. Compilers (`DEVTOOLS`) and `CMDS_BY` never go into an image.
5. Ports hold makefiles that build from `SRC/`, plus only board-specific
   code (start-up, tick, clock, QBOOT HAL). Chips usable by many systems
   (e.g. 16450) belong in `SRC/`; `Q9/SRC/` is for special cases.
6. QBOOT: universal boot code over a small HAL; CPU part per family, HAL
   implementation per board in the port; based on the existing `Q9-Boot`.
   No QBOOT for x86 yet (GRUB/QEMU).

## Development systems and qmake

qmake configuration name: `<system><compiler><target>`. Systems: `A` macOS
arm64, `I` macOS x86_64, `W` Windows 11, `L` Linux Debian x86_64, `R` Linux
Raspberry OS arm64, `Q` Q9/68k, `P` Q9/x86. Example: `AQP` = macOS arm64,
QCC, target Q9/x86. One configuration file for all: `Q9/SYS/qmake.conf`
(hosts via `$Q9SDK`, Q9 systems as `/dd/SYS/qmake.conf`).

Every producer writes to `Q9/<CPU>/CMDS_BY/<config>/`; all QCC results must
be equal except date, edition, IDs, parity and CRC. Comparisons with
Microware XCC/CC (68k only) stay local and never enter the repository.

## Repositories

`Q9SDK/` with `DOC/` = umbrella repository `Q9-SDK`; `SRC/` = `Q9-OS`,
`SRC/QCC/` = `Q9-QCC`, `SRC/TOOLS/` = `Q9-Tools`, `SRC/QBOOT/` = from
`Q9-Boot`. The umbrella records which states fit together; users later get
a ready SDK package per development system.

## Open

Submodules or script; whether `Q9/` and `DEVTOOLS/` are committed or
built; image profiles; need for `Q9/<CPU>/SYS`; qmake search rule and
letter `P`; move interface headers to `Q9/<CPU>/DEFS` without the `_x86`
suffix.
