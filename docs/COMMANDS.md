# Commands

Every command at the `gpos>` prompt in the v2.1 image, taken from the OS's own command list. Type `help` on the board to see the same list.

Commands marked **Root** need `login` first. Some also need a scoped elevation with `mod` (for example `mod app.install`).

## Shell

| Command | What it does |
|---|---|
| `help` | List commands with one-line descriptions |
| `about` | Print the system's design principles |
| `clear` | Clear the terminal screen |
| `version` | Print the OS version and build target |
| `exit` | Exit the shell |

## Identity and access

| Command | What it does |
|---|---|
| `passwd` | Set or change the Root password |
| `passwd --status` | Root credential state and password policy |
| `passwd --provision` | Provision Root with offline entropy (local silent input only) |
| `login` | Authenticate Root and open a boot-bound session |
| `logout` | Close the current session |
| `whoami` | Authority mode (root / anom) and visibility |
| `mod` | Structured operator elevation: `mod <op>`, `-l`, `-v`, `-k`, `--lease` |
| `anom` | ANOM security mode (Audited Non-Observable Mode) |
| `captable` | Capability table: objects, capabilities, authorization outcomes |

## Processes and scheduling

| Command | What it does |
|---|---|
| `ps` | List processes with pid, name, phase, ticks and status |
| `spawn` | Create a named test process |
| `kill` | Stop a process by pid |
| `sleep <ticks>` | Block the caller in the scheduler for N ticks |
| `sched2` | Scheduler stats: run states, vruntime, deadline and wheel counters |
| `top` | Live phase monitor |
| `dashboard` | Operator dashboard |

## Memory

| Command | What it does |
|---|---|
| `mem` | Memory page phase tags |
| `pmm` | Physical memory manager stats: frames, allocations, frees, quarantines |
| `pmm selftest` | Real allocate / write / verify / free / reallocate round trip |
| `phasecache` | PhaseCache stats: hits, misses, trust rejections, size |

## Files (PhaseFS)

| Command | What it does |
|---|---|
| `ls` | List a directory |
| `cat` | Read a file |
| `write` | Write text to a path |
| `mkdir` | Create a directory |
| `rename` | Rename a path |
| `stat` | Show a path's phase tag |
| `open` | Mint a capability for a path |
| `close` | Revoke a capability handle |

## State, integrity and audit

| Command | What it does |
|---|---|
| `state` | StateClock summary and StateDomain VM commands |
| `clock` | StateClock view and operator controls |
| `root` | State roots |
| `audit` | StateChain audit |
| `watchdog` | StateChain watchdog view |
| `checkpoint` | Seal an HMAC integrity checkpoint |
| `checkpoint-auth` | Secret-backed checkpoint HMAC |
| `trace` | Recent kernel trace events |
| `log` | Topology reflection log |
| `topo` | Topology events |
| `phase` | Subsystem phase counts |
| `curvature` | Causal-curvature watchdog: defect rate and rolling z-score |
| `dump` | Combined state, processes, registers and trace |

## Phase CPU, VM and accelerators

| Command | What it does |
|---|---|
| `isa` | Instruction set reference table |
| `run` | Paste a program (end with `.end`) or run a named program |
| `regs` | VM register file, if a program has run |
| `g1p` | G1P FPGA accelerator: info, exec, reflect, selftest, consensus |
| `g64` | G64 phase-fabric sidecar (research, compared against an oracle) |
| `phaseperf` | Phase math backend, queues, benchmark, verification |
| `phase-benchmark` | Phase math benchmark (integer / scalar on the board) |
| `phi-stability` | PHI-STABILITY full-stack stress test |

## Apps and plugins (PhaseStack)

| Command | What it does |
|---|---|
| `app` | Verified apps: `verify`, `install`, `list`, `info`, `run`, `stop` |
| `plugin` | Verified plugins, each with its own program and VM, capabilities intersected |

## Diagnostics (PhaseDoctor suite, all read-only)

| Command | What it does |
|---|---|
| `phasedoctor` | Consolidated report. Options: `--list`, `--math`, `--security`, `--system`, `--quick`, `--full`, `--hardware`, `--report`, `--subsystem <name>`. `--live` runs the exercises now (needs `login` and `mod app.install`) |
| `phaseoracle` | Independent math verification (`--rust`, `--hw`, `--list`) |
| `phasecore` | Mathematical-core diagnostics |
| `phaseproof` | Algebraic properties and conformance |
| `phaselens` | Static map of where the phase mathematics is used |
| `phasecheck` | Readiness report: checked vs static vs unverified |
| `phasepulse` | Timing and runtime monitoring: measured vs static vs historical |
| `phasesentinel` | Diagnostic of the Sentinel subsystem |
| `phaseintegrity` | Math consistency, data integrity, authentication, crypto |
| `phaseforge` | Bounded checks and stress / endurance capability map |
| `phasebreaker` | Security audit report: historical corrections vs current checks |
| `phaseguard` | PhaseGuard observer (research build) |
| `sentinel` | PhaseSentinel status, evidence, certificate, quarantine (Root) |

## System and devices

| Command | What it does |
|---|---|
| `host` | Machine identity, devices and network summary |
| `irqreg` | Interrupt registry: per-IRQ counts, storm mask, ring drops |
| `net` | GEM0 Ethernet ladder and raw wire (EtherType 0x88B5) |
| `phaselink` | PhaseLink over Ethernet: init, send, receive, replay |
| `phasenet` | PhaseNet native state network (loopback, simulation, stream) |
| `ai` | AI control over PhaseLink (inbound) |

`ssh` and outbound `ai ask` are listed by `help` but run only in the hosted (PC) build, not on the board.
