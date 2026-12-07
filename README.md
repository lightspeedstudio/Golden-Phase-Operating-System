![Golden Phase OS](assets/banner.webp)

# Golden Phase OS

**Golden Phase Operating System** is a bare-metal operating system for the Zynq-7000 (ARM Cortex-A9 + FPGA), built on the Golden Phase mathematical kernel.

It runs directly on the hardware with no Linux underneath. A custom **Phase CPU** lives in the FPGA fabric beside the ARM cores, and the system has its own language, **Golden Phase Language (GPL)**.

*Deterministic · Modular · Embedded*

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

## Source code

**The full open-source code is available now on request.** Email the founder at **lightspeedstudio.io@gmail.com** or **support@lightspeedstudio.io**.

**The full source code will be re-released here soon**, as clean, board-verified releases.

## License

© LightSpeed Studio, LLC. All rights reserved. License terms will be published with the first source release.
