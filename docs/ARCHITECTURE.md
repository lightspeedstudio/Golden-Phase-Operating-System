# Architecture

Golden Phase OS is a bare-metal operating system: it runs directly on the Zynq-7000, with no Linux or other OS underneath. The ARM cores run the kernel, and the FPGA holds a custom processor, the **Phase CPU**, plus accelerators.

## Layers

| Layer | Parts |
|---|---|
| Applications | Verified PhaseStack apps and plugins |
| System services | PhaseFS, StateChain, identity and capabilities, PhaseSentinel, PhaseDoctor diagnostics |
| Kernel | Scheduler, memory manager, MMU isolation, syscalls, interrupts, StateClock |
| Drivers | SD card, UART, timers, interrupt controller, Ethernet (GEM0), USB |
| Hardware | ARM Cortex-A9 x2, FPGA: Phase CPU, G1P, G64S |

## The mathematical core

Everything is built on the Golden Phase mathematics: four phase states, **Φ0 to Φ3**, with `compose` and `reflect` operations. There is one authority for this math in the kernel. The FPGA hardware, the Phase CPU and the diagnostics are all checked against it.

## Hardware

| Part | Where | Role |
|---|---|---|
| CPU0 | ARM Cortex-A9 | Kernel and isolated applications |
| CPU1 | ARM Cortex-A9 | Kernel-only work |
| G1P | FPGA, `0x40000000` | Phase math accelerator |
| G64S | FPGA, `0x40001000` | Phase-fabric sidecar |
| Phase CPU | FPGA, `0x40002000` | Custom processor that runs Phase programs, with a 16-lane vector unit (ISA-2) |

## The Phase CPU instruction set

The Phase CPU is LightSpeed Studio's own processor, and its instruction set is LightSpeed Studio's own. It is **built on the Golden Phase algebra, not on Boolean logic**: registers and memory cells hold phase states (Φ0 to Φ3), not true/false bits, and the core operations are `compose` and `reflect`, not AND / OR / NOT.

| Group | Instructions |
|---|---|
| Phase algebra | LOAD, COMPOSE, REFLECT, THRESHOLD, ENERGY |
| Phase arithmetic | KLEIN, MUL, INV, INVOL, DIV |
| Control flow | JMP, JZ, JNZ, CALL, RET, HALT |
| Stack and memory | PUSH, POP, LOADMEM, STOREMEM (phase cells) |
| Multi-cell phase numbers | ACMP, ASTEP |
| Output streams | PRINT, OUTW |
| ISA-2 vector | 16-lane phase vector operations |

## Boot sequence

GPOS boots with **GP-S1, the LightSpeed Studio bootloader**. It replaces the vendor's first-stage loader: after the chip's built-in BootROM, every step is LightSpeed Studio code.

| Step | What happens |
|---|---|
| 1 | Zynq BootROM reads `BOOT.BIN` from the SD card |
| 2 | **GP-S1, the LightSpeed Studio bootloader**: clocks, DDR memory, SD card |
| 3 | Image header and signature checked (software) |
| 4 | FPGA bitstream loaded (Phase CPU, G1P, G64S) |
| 5 | Kernel handoff, jump to `0x00100060` |
| 6 | Kernel: MMU isolation, PhaseFS journal recovery, subsystems awaken, CPU1 online |
| 7 | Hardware self-tests (G1P, G64S, Phase CPU, GPL, ISA-2), then the `gpos>` shell |

## Storage

| Part | Role |
|---|---|
| FAT32 partition | `BOOT.BIN` and files |
| Journal partition (8 MiB) | PhaseFS journal: changes are recorded and recovered after a power loss |
| PhaseFS | The OS file system: every file and directory carries a phase tag |

## Integrity and security

| Part | Role |
|---|---|
| StateChain | Append-only ledger of state changes, rolled into Merkle roots |
| Boot roots | `EquationRoot`, `BootSessionRoot` and `AppRegistryRoot` printed at every boot |
| Identity | Root password set by the user; login opens a session bound to that boot |
| Capabilities | Files and objects are opened through capabilities that can be revoked |
| `mod` | Scoped, time-limited elevation instead of a permanent superuser shell |
| PhaseSentinel | Watches the system and can quarantine |
| PhaseDoctor | Read-only diagnostics that separate measured results from static or unverified ones |

## Golden Phase Language (GPL)

GPL is the system's own programming language. Its compiler runs **on the Phase CPU itself**: at boot, the board assembles the compiler, compiles test programs and runs them, including vector programs on ISA-2.
