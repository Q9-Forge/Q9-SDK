# Q9-Forge work list

Pending work for all repositories. When done, replace ⬜ with ✅.

German version: [WORKPLAN_de.md](WORKPLAN_de.md)

## Rules

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ✅ | Fixed-width types in CODING_RULES | Ada | Q9SDK #17 |
| ✅ | No `long`, layout rules for external formats | Ada | Q9SDK #18 |

## ARM64: together with Boisy

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Reply mail to Boisy | Andreas |  |
| ⬜ | Give access to `DrPitre/Q9-OS` and `DrPitre/Q9-Tools` | Boisy |  |
| ⬜ | Bring the kernel branch `work/pi400-native` onto `main` (keep #70–#74) | Boisy |  |
| ⬜ | Kernel: link accounting | Boisy |  |
| ⬜ | Kernel: exit does not release explicit links (after the common base) | Boisy |  |
| ⬜ | Packager: accept 128-bit literal loads (reloc 299) | Boisy |  |
| ⬜ | Check `MODULE_FORMAT.md`/`ABI.md` against the loader and the linkers | Ada |  |
| ⬜ | Q9-Flux and `q9boot.elf` supply memory ranges for the new kernel | Ada |  |

## ARM64: QCC to LP64/AAPCS64

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ✅ | Mixed QCC/clang ABI test (baseline 5 of 38) | Ada | Q9-QCC #58 |
| ⬜ | `long` = 8 bytes, structure layout (bugs 24, 27) | Ada |  |
| ⬜ | `long long`/`double` in registers (bugs 27, 32) | Ada |  |
| ⬜ | Extend narrow parameters, signed `char`/`short` (bugs 15, 36) | Ada |  |
| ⬜ | Structures by value (bug 22) | Ada |  |
| ⬜ | Variadic calls (bug 33) | Ada |  |
| ⬜ | Initialized pointers (bugs 34, 35) | Ada |  |
| ⬜ | Rebuild the library and the native compiler image | Ada |  |
| ⬜ | Link the clang tools against the library, remove the port runtime | Ada / Boisy |  |

## 68k

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Memory use of the tools (`qr68k` 42 MB → runs on the Q9) | Ada |  |
| ⬜ | Decide the open calling-convention questions (`tc_` prefix, `static`, fallback mode) | Andreas |  |
| ⬜ | One calling convention, remove the adapters | Ada |  |

## Smaller items

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Line ends in files: decide LF or CR | Andreas |  |
| ⬜ | C library: `assert.h`, `_os_setcrc`, `_os_gs_fdaddr`, `_os_getime`, `sethostname` | Ada |  |
| ⬜ | Network: RPC client (phase E) | Ada |  |
| ⬜ | Tools red/yellow: `events`, `mdir`/`devs`/`procs`, `mbr`, `ident`, MEDIA `-?` | Ada |  |
| ⬜ | Start and function test of all tools as a script in the repository | Ada |  |
