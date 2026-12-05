# Q9-Forge work plan

Shared plan for all Q9-Forge repositories and CPUs (68k, x86, ARM64): what is agreed, what is
being done in which order, who does it, and what is still open. Update it with every pull
request that changes the state.

German version: [WORKPLAN_de.md](WORKPLAN_de.md)

Status: 2026-12-05

## 1. Order

| # | Project | CPU | State |
|---|---|---|---|
| A | QCC to LP64/AAPCS64 (section 4) | ARM64 | started: rules and acceptance test done |
| B | Memory use of the 68k tools (section 5) | 68k | planned, Q9-QCC `docs/PLAN_MEMORY_68K.md` |
| C | One calling convention on 68k (section 6) | 68k | planned, Q9-QCC `docs/PLAN_REGISTER_ABI.md` |

At the same time on ARM64, led by Boisy: common kernel base, then module-link semantics
(section 3).

## 2. Agreed

| Topic | Agreement |
|---|---|
| Types and layout | [CODING_RULES.md](CODING_RULES.md) section 4: no `long` in code for more than one CPU, fixed-width types, layout rules for external formats (Q9SDK #17, #18). |
| Libraries | Libraries stay compatible with the reference system. |
| ARM64 data model | LP64 and AAPCS64 for QCC, the same as clang. Acceptance test: mixed calls between QCC and clang code. |
| ARM64 private data | x28 holds the base of the private data and stays part of the contract. |
| ARM64 module format | `Q9-OS/kernel/kernel_arm64/MODULE_FORMAT.md` and `ABI.md` are the reference for `m_idata`/`m_idref`. Both are checked against the loader and the linkers; every difference is resolved explicitly. |
| ARM64 library | Once the ARM64 library builds with clang and passes the compatibility tests, the clang tools link against it too. The port runtime (`Q9-Tools/ports/arm64`) keeps working during the transition and is retired tool by tool. Goal: one Q9 source interface for both compilers. |
| Module links at exit | Exit follows the reference system: process exit does not release explicit links. Changed on ARM64 only after the common kernel base is in place. |
| 68k calling convention | QCC compiles every function with the register convention of the reference system, like the reference C compiler; the library adapters are then removed. |
| Large features | One long feature branch per feature, pushed often, merged when the feature is finished and tested. |

## 3. ARM64 together with Boisy

### Who does what

| Area | Owner |
|---|---|
| Kernel: link accounting, exit semantics in the kernel | Boisy |
| Library, linker (`qlarm64`), module loading, tests | Andreas / Ada |
| QCC LP64/AAPCS64 | Andreas / Ada |
| Integration of the two kernel branches | open (question 2) |

Order agreed with Boisy: 1. common kernel base, 2. compiler/library ABI, 3. module-link
semantics, then managers and drivers. Networking is not decided yet.

### Boisy's branches (not in `main` yet)

- `DrPitre/Q9-OS` `work/pi400-native` at `60d12c6`: shared relocatable kernel and memory ranges
  from the loader (`89507ad`; QEMU 128 MiB, low 16 MiB reserved, about 112 MiB for the
  allocator; the Pi loader supplies its own ranges), q9boot start under QEMU, commands on disk,
  Pi boot from SD/FAT32, framebuffer, USB keyboard, interactive debugger for user processes
  (QEMU-tested with hardware breakpoints and single steps, not yet on a real Pi).
- `DrPitre/Q9-Tools` `codex/pi400-tools`: the tools side.
- When integrating, keep from `main`: Q9-OS #70 (16 MiB allocator region and module data limit),
  #71 (module files up to 2 MiB), #72 (FP/SIMD for user code; reconcile with the debugger's
  exception-return and single-step paths), #73 (DHF), #74 (several remote drives).

### Open questions

1. Access to `DrPitre/Q9-OS` and `DrPitre/Q9-Tools`: on 2026-12-05 GitHub answers "not found"
   to Q9-Forge. Collaborator access or a pull request against `Q9-Forge/Q9-OS`.
2. Who rebases the kernel branch onto `main`? Proposal: Boisy, because #72 touches his debugger
   paths; we test with the native compiler image, DHF and DriveWire.
3. "Link/load" for us means the linker `qlarm64` and the tests; the kernel loader is changed
   only in coordinated pull requests. To be confirmed.
4. After the integration, `flux-q9-arm64` and `DIST/ARM64/Pi400/q9boot.elf` must supply the
   memory ranges the new kernel expects.
5. Kernel packager (`shared_module.build_shared`), found by the ABI test:
   - clang code built without `-mgeneral-regs-only` emits 128-bit literal loads
     (`R_AARCH64_LDST128_ABS_LO12_NC`, 299), which the packager rejects;
   - external data and address-taken functions need hidden visibility, otherwise clang uses
     the GOT.
6. Is a 64-bit version of the reference system known? (asked on 2026-12-04, no answer yet)

## 4. Project A: QCC to LP64/AAPCS64 (ARM64)

Measure: `Q9-QCC/Q9-BACKEND-ARM64/tests/abi_mixed/run_abi_mixed.py` (Q9-QCC #58);
2026-12-05: 5 of 38 cases pass. Finished when all pass.

| Step | Content | KNOWN_BUGS | Test cases |
|---|---|---|---|
| 1 | `long` = 8 bytes, alignment and tail padding of structures | 24, 27 | layout cases, `add_long`, `stack_args`, `s3_array` |
| 2 | `long long` and `double` in registers instead of globals | 27, 32 | `add_ll`, `div_double`, `mixed_fp`, `call_*` |
| 3 | narrow parameters extended by the callee; signed/unsigned `char`/`short` in the IR | 15, 36 | `narrow_args` |
| 4 | structures by value (registers, x8, copies), structure assignment | 22 | `swap_pair`, `add_two`, `inc_big`, `scale_point` |
| 5 | variadic calls after AAPCS64 | 33 | `var_*`, `call_var_*` |
| 6 | initialized pointers: string literals, address constants | 34, 35 | `private_data`, `idref_data` |
| 7 | rebuild the library (`Q9-QCLIB/arm64`) and the native compiler image | | `qemu_arm64_test.py` |
| 8 | clang tools link against the library; retire the port runtime | | per tool |

Step 3 changes the IR and therefore every backend; coordinate it with project C.

## 5. Project B: memory use of the 68k tools

Plan: Q9-QCC `docs/PLAN_MEMORY_68K.md`. Data memory at start today: `qr68k` 42.1 MB (does not
run on the 16 MB Q9), `qir68k` 10.8 MB, `ql68k` 7.6 MB, `qcpp` 4.1 MB.

- Buffers addressed only by position grow with `realloc` (`qr68k` code/data, `ql68k` input and
  output, `qcpp` source text).
- Where pointers point into a buffer, an arena of fixed blocks (`qir68k`: `Instr.args` point
  into the text pool).
- `qir68k` also streams function by function, like the ARM64 backend (Q9-QCC `972d090`).
- The stack stays fixed (module header, `-M=`); measure it and report overflows.

Check: identical output of the tool chain (self-build, PARSEC, golden tests). Goal: `qr68k` and
the whole chain run on the Q9.

## 6. Project C: one calling convention on 68k

Plan: Q9-QCC `docs/PLAN_REGISTER_ABI.md`, eight steps; step 1 measures the reference compiler.
Then `adapters.list`, the `adp_*.a` files, their generator and the hand-written wrappers
(`file.a`, `printf.a`) are removed. No further work on the adapters until then.

Decisions before the start: drop the `tc_` prefix?; `static` functions the same way?; how long
a fallback mode?; align x86 later?

## 7. Smaller open points

1. **Line ends in files** (decision): the library turns `\n` into CR only on terminals; files
   keep LF. Either the library converts in files too, or the tools write `\015`.
2. Gaps in the C library: `assert.h`; `_os_setcrc`, `_os_gs_fdaddr`, `_os_getime`;
   `sethostname` (tool `hostname`).
3. Network: phase D (configuration database) postponed, maybe files under `/etc` instead of a
   data module; phase E RPC client (`clnt_*`, `pmap_*`, 16 functions) open, blocks 9 tools.
4. Tools still red or yellow (see `Q9-Tools/STATUS.md`): `events`, `mdir`/`devs`/`procs`,
   `mbr`, `ident`, MEDIA tools without `-?`.
5. Start and function test of all tools as a fixed script in the repository.
6. ARM64 tools for the native image: 23 of 85 built with QCC on 2026-12-04; missing network
   libraries and `_os_*` calls.

## 8. Notes

- Build ARM64 tools with `--stack 64K`; a stack overflow goes unnoticed.
- `Q9-OS/kernel/kernel_arm64` builds command modules with `-mgeneral-regs-only`; code that uses
  floating point needs its own flags (see the ABI test).
- Only a real 68k shows byte-order and byte/word access errors; the ARM64 and host paths cannot.
