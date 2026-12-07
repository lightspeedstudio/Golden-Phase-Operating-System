# Features and status

What Golden Phase OS v2.1 does, and how far each part is proven. **Verified on the board** means it ran on the physical Zynq-7000 board and passed, with the UART output as evidence. Nothing here is counted as verified from simulation or a PC alone.

## Verified on the board

| Feature | Evidence on v2.1 |
|---|---|
| Boot chain: own stage-1 loader, SD card, FPGA load, kernel handoff | `SD INIT`, `IMAGE HEADER`, `PL`, `HANDOFF` all PASS |
| Signed boot image (software check) | `BOOT AUTH SOFTWARE PASS` |
| Dual-core ARM: CPU1 online | `CPU1: ONLINE`, 32/32 ping and 16/16 burst in order |
| Memory isolation (MMU): apps isolated on CPU0, kernel write-xor-execute | Printed at boot |
| Phase CPU in the FPGA: scalar instructions, memory, calls, stack, Klein / multiply / inverse / divide | Every `PCPU` test OK |
| Phase CPU vector unit (ISA-2) | 19/19 pass; vector equals scalar equals model; measured speedups 14.5x, 18.7x, 3.6x |
| Phase CPU throughput | 533,333,333 lane operations per second, measured |
| G1P accelerator in the FPGA | 64/64 compose / reflect traces match |
| G64S phase-fabric sidecar | compose 16/16, reflect 4/4 |
| Golden Phase Language (GPL) compiler running on the Phase CPU | GPL compiler (12,859 words) assembled on the board; test programs PASS |
| PhaseFS file system with a journal on the SD card | Journal found and recovered at boot |
| StateChain Merkle ledger | Online at boot; ledger root equals recomputed root |
| Mathematical core checked on the Phase CPU | PhaseOracle 40/40, PhaseCore 29/29, PhaseProof 27/27 |
| Full diagnostic run (`phasedoctor --live`) | **162 checks, 162 pass, 0 fail** |
| Root identity: password set by the user, login sessions | `passwd`, `login` |
| Physical memory manager self-test | 6/6 |
| PhaseSentinel exercise | 7/7 |
| Watchdog | 5/5 |
| Fault injection and recovery (live clock tick skip) | Recovered, 5/5 |
| Verified apps (PhaseStack) | `mod app.install` |
| USB host: keyboard and mouse | Used on the board with this image |
| Ethernet: PhaseLink over GEM0 (EtherType 0x88B5) | Working on the board; started with `net init` |

## Feature groups

**Board** = runs on the v2.1 board image. **Hosted** = runs in the PC build of GPOS.

| Group | What it gives you | Runs on |
|---|---|---|
| PhaseFS file system | Phase-tagged files and directories, path locking, integrity records, topology logs, checksums, StateChain tracking, SD journal | Board |
| StateChain integrity | Append-only per-object event chains, cryptographic hashes, Merkle roots, sealed checkpoints, watchdog, boot-session and equation roots | Board |
| AI control layer | A process and phase state per AI job, Φ3-gated authorization, rejection of unauthorized actions, input/output hashes, tracing, cancellation and isolation | Board (inbound over PhaseLink); Hosted (outbound) |
| ANOM privacy mode | Public commitments instead of protected values, passphrase-gated access, quarantine controls | Board (mode and commitments); Hosted (encrypted overlay) |
| Secure remote operation | Audited SSH: Ed25519 keys, authorized-key management, session tracking, command auditing, same rules as the local terminal | Hosted |
| PhaseLink and PhaseNet | Phase networking over Ethernet: byte-to-phase encoding, proof-framed messages, replay detection, quarantine before trust, loopback and multi-node simulation | Board |
| Engineering terminal | Files, processes, inspection, debugging, networking, phase operations, security, benchmarking, AI control | Board (76 commands); Hosted (90+, adds editor, scripting, SSH) |
| Hardware-aware operation | Reports CPUs, workers, memory, devices and the active math backend; absent hardware reported as absent | Board |

## In progress

| Feature | Where it stands |
|---|---|
| Secure boot with a hardware root of trust | The image signature is checked in software; hardware-backed keys are not in place yet |
| Authenticated checkpoints that persist across reboots | Checkpoints are checked within a boot; cross-reboot rollback detection needs a hardware-backed secret |
| Sentinel recovery path | Needs a pinned trust anchor |
| Further fault-injection tests: memory, address and checkpoint corruption | Designed, not yet run on the board |

## Research only

| Feature | Note |
|---|---|
| IPC | In the research build, not part of a production image |
| `ssh`, outbound AI | Hosted (PC) build only |

The board prints its own status. Run `phasedoctor` on your board to see what it measures and what it reports as not yet measured.
