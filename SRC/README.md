# SRC

Sources of the Q9 system. Every directory below is a repository of its own
and is checked out here; the directories stay empty in this repository.

| Directory | Repository | Content |
|---|---|---|
| `Q9-OS/` | `Q9-Forge/Q9-OS` | kernel, I/O manager, file managers, drivers, interface headers |
| `Q9-QCC/` | `Q9-Forge/Q9-QCC` | C compiler and qmake |
| `Q9-Tools/` | `Q9-Forge/Q9-Tools` | Q9 programs for the target system |
| `Q9-Boot/` | `Q9-Forge/Q9-Boot` | QBOOT boot code with its HAL |
| `Q9-Flux/` | `Q9-Forge/Q9-Flux` | emulator (built into `DEVTOOLS/`) |

How the repositories are fetched (submodules or a setup script) is still
open; see `DOC/02_sdk_structure.md`.
