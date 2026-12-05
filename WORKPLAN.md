# Workplan

## General

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ✅ | Fixed-width types in CODING_RULES | afoe | Q9SDK #17 |
| ✅ | No `long`, layout rules for external formats | afoe | Q9SDK #18 |
| ⬜ | Line ends in files: decide LF or CR | afoe |  |
| ⬜ | C library: `assert.h`, `_os_setcrc`, `_os_gs_fdaddr`, `_os_getime`, `sethostname` | afoe |  |
| ⬜ | Network: RPC client (phase E) | afoe |  |
| ⬜ | Start and function test of all tools as a script in the repository | afoe |  |

## ARM64

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ✅ | Reply mail to Boisy | afoe |  |
| ⬜ | Give access to `DrPitre/Q9-OS` and `DrPitre/Q9-Tools` | Boisy |  |
| ⬜ | Bring the kernel branch `work/pi400-native` onto `main` (keep #70–#74) | Boisy |  |
| ⬜ | Kernel: link accounting | Boisy |  |
| ⬜ | Kernel: exit does not release explicit links (after the common base) | Boisy |  |
| ⬜ | Packager: accept 128-bit literal loads (reloc 299) | Boisy |  |
| ⬜ | Check `MODULE_FORMAT.md`/`ABI.md` against the loader and the linkers | afoe |  |
| ⬜ | Q9-Flux and `q9boot.elf` supply memory ranges for the new kernel | afoe |  |
| ✅ | Mixed QCC/clang ABI test (baseline 5 of 38) | afoe | Q9-QCC #58 |
| ⬜ | QCC: `long` = 8 bytes, structure layout (bugs 24, 27) | afoe |  |
| ⬜ | QCC: `long long`/`double` in registers (bugs 27, 32) | afoe |  |
| ⬜ | QCC: extend narrow parameters, signed `char`/`short` (bugs 15, 36) | afoe |  |
| ⬜ | QCC: structures by value (bug 22) | afoe |  |
| ⬜ | QCC: variadic calls (bug 33) | afoe |  |
| ⬜ | QCC: initialized pointers (bugs 34, 35) | afoe |  |
| ⬜ | Rebuild the library and the native compiler image | afoe |  |
| ⬜ | Link the clang tools against the library, remove the port runtime | afoe / Boisy |  |

## 68K

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Memory use of the tools (`qr68k` 42 MB → runs on the Q9) | afoe |  |
| ⬜ | Decide the open calling-convention questions (`tc_` prefix, `static`, fallback mode) | afoe |  |
| ⬜ | One calling convention, remove the adapters | afoe |  |
| ⬜ | Tools red/yellow: `events`, `mdir`/`devs`/`procs`, `mbr`, `ident`, MEDIA `-?` | afoe |  |

## x86

| ✓ | Task | Who | PR |
|:-:|---|---|---|
| ⬜ | Make the x86 library build | afoe |  |
| ⬜ | math, env, errno, dir also for x86 | afoe |  |
