![Golden Phase OS](assets/banner.webp)

# Golden Phase OS

**Golden Phase Operating System** is a bare-metal operating system for the Zynq-7000 (ARM Cortex-A9 + FPGA), built on the Golden Phase mathematical kernel.

It runs directly on the hardware with no Linux underneath, and boots with **GP-S1, the LightSpeed Studio bootloader**. A custom **Phase CPU** lives in the FPGA fabric beside the ARM cores, with LightSpeed Studio's own instruction set **built on the Golden Phase algebra, not on Boolean logic**. The system has its own language, **Golden Phase Language (GPL)**.

*Deterministic · Modular · Embedded*

**[Explore the complete system →](https://lightspeedstudio.github.io/Golden-Phase-Operating-System/docs/GPOS_COMPLETE_SYSTEM.html)**

## Architecture

| Layer | What it is |
|---|---|
| Applications | Programs running on Golden Phase OS |
| System services | File system (PhaseFS), StateChain ledger, diagnostics (PhaseDoctor) |
| Drivers / HAL | SD card, UART, USB, timers, interrupts |
| Kernel | Bare-metal kernel built on the Golden Phase mathematical core |
| Hardware | Zynq-7000: ARM Cortex-A9 + FPGA with the Phase CPU |

## Status

Golden Phase OS boots and runs on the Zynq-7000 board. On the current research image, the built-in diagnostic suite (PhaseDoctor) executes **162 checks with 0 failures**, including the mathematical core verified on the physical Phase CPU.

| Area | Status |
|---|---|
| Mathematical core (PhaseOracle, PhaseCore, PhaseProof) | Verified on the board |
| Phase CPU in the FPGA | Running on the board |
| Watchdog and fault recovery | Tested on the board |
| Secure boot / hardware root of trust | In progress |
| Production release | In progress |

## Run it

A bootable image for the **Zynq-7000 PZ7020** board is on the [Releases](https://github.com/lightspeedstudio/Golden-Phase-Operating-System/releases) page. Prepare the SD card with the scripts in [`setup/`](setup/README.md) (Windows and Linux), set the board to SD boot, and open the serial console at 115200 8-N-1.

## Documentation

| Doc | What's in it |
|---|---|
| [Getting started](docs/GETTING_STARTED.md) | SD card setup, boot, first commands |
| [Commands](docs/COMMANDS.md) | Every command at the `gpos>` prompt |
| [Features](docs/FEATURES.md) | What the OS does and what is verified on the board |
| [Architecture](docs/ARCHITECTURE.md) | Layers, hardware, boot sequence, storage, security |
| [Complete system](https://lightspeedstudio.github.io/Golden-Phase-Operating-System/docs/GPOS_COMPLETE_SYSTEM.html) | Full reference: every subsystem with its v2.1 board status |

## Source code

**The full open-source code is available now on request.** Email the founder at **lightspeedstudio.io@gmail.com** or **support@lightspeedstudio.io**.

**The full source code will be re-released here soon**, as clean, board-verified releases.

## License

© LightSpeed Studio, LLC. All rights reserved.

The release binary is free to download and run on your own board for personal, evaluation and research use. Redistribution, modification or commercial use requires written permission from LightSpeed Studio, LLC. License terms for the source code will be published with the source release.
