# Workplan

## General

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ✅ | Fixed-width types in CODING_RULES | Andreas | Q9SDK #17 |
| ✅ | No `long`, layout rules for external formats | Andreas | Q9SDK #18 |
| ⬜ | Line ends in files: decide LF or CR | Andreas |  |
| ⬜ | C library: `assert.h`, `_os_setcrc`, `_os_gs_fdaddr`, `_os_getime`, `sethostname` | Andreas |  |
| ⬜ | Network: RPC client (phase E) | Andreas |  |
| ⬜ | Start and function test of all tools as a script in the repository | Andreas |  |

## ARM64

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ✅ | Reply mail to Boisy | Andreas |  |
| ⬜ | Give access to `DrPitre/Q9-OS` and `DrPitre/Q9-Tools` | Boisy |  |
| ⬜ | Bring the kernel branch `work/pi400-native` onto `main` (keep #70–#74) | Boisy |  |
| ⬜ | Kernel: link accounting | Boisy |  |
| ⬜ | Kernel: exit does not release explicit links (after the common base) | Boisy |  |
| ⬜ | Packager: accept 128-bit literal loads (reloc 299) | Boisy |  |
| ⬜ | Check `MODULE_FORMAT.md`/`ABI.md` against the loader and the linkers | Andreas |  |
| ⬜ | Q9-Flux and `q9boot.elf` supply memory ranges for the new kernel | Andreas |  |
| ✅ | Mixed QCC/clang ABI test (baseline 5 of 38) | Andreas | Q9-QCC #58 |
| ⬜ | QCC: `long` = 8 bytes, structure layout (bugs 24, 27) | Andreas |  |
| ⬜ | QCC: `long long`/`double` in registers (bugs 27, 32) | Andreas |  |
| ⬜ | QCC: extend narrow parameters, signed `char`/`short` (bugs 15, 36) | Andreas |  |
| ⬜ | QCC: structures by value (bug 22) | Andreas |  |
| ⬜ | QCC: variadic calls (bug 33) | Andreas |  |
| ⬜ | QCC: initialized pointers (bugs 34, 35) | Andreas |  |
| ⬜ | Rebuild the library and the native compiler image | Andreas |  |
| ⬜ | Link the clang tools against the library, remove the port runtime | Andreas / Boisy |  |

## 68K

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Memory use of the tools (`qr68k` 42 MB → runs on the Q9) | Andreas |  |
| ⬜ | Decide the open calling-convention questions (`tc_` prefix, `static`, fallback mode) | Andreas |  |
| ⬜ | One calling convention, remove the adapters | Andreas |  |
| ⬜ | Tools red/yellow: `events`, `mdir`/`devs`/`procs`, `mbr`, `ident`, MEDIA `-?` | Andreas |  |

## x86

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Make the x86 library build | Andreas |  |
| ⬜ | math, env, errno, dir also for x86 | Andreas |  |
