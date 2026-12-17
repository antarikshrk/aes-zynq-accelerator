# Project Overview

AES-128 encryption accelerator on a Zynq-7000 (Zybo Z7-10). The ARM core sends a key and plaintext blocks; the FPGA fabric encrypts them and sends ciphertext back. ECE 8903 Special Problems, Georgia Tech.

## Team

| Person | Owns |
| --- | --- |
| Antariksh | RTL, system blocks, Vivado integration, Vitis driver |
| Ashish | Golden model, vectors, UVM testbench, coverage, board KAT tests |

## Data flow

```
Zynq PS -> AXI DMA -> Ingress FSM -> Sync FIFO (shallow) -> Streamer -> AES Core -> Streamer -> Sync FIFO (deep) -> Egress FSM -> AXI DMA -> Zynq PS
Zynq PS -> AXI-Lite (key_gpio) -> Key Schedule -> 11 round keys -> AES Core
```

## Modules

| Module | File | Status |
| --- | --- | --- |
| AES package (S-box, round functions) | `rtl/aes_pkg.sv` | Done |
| AES core (11-stage pipeline) | `rtl/aes_core.sv` | Passes 1 KAT; open bugs |
| Key schedule (1 round key/cycle) | `rtl/key_scheduler.sv` | Passes 1 KAT; open bugs |
| Key AXI-Lite registers | `rtl/key_gpio.sv` | Doesn't compile |
| Sync FIFO | not in repo | Written, not pushed |
| Ingress FSM, Streamer, Egress FSM, Top | not in repo | Not started |

## Targets

| Item | Value |
| --- | --- |
| Clock | 100 MHz |
| Core latency | 11 cycles |
| Core throughput | 1 block/cycle (1.16 Gbps budgeted end-to-end) |
| Key AXI-Lite map | `0x00`–`0x0C` KEY0–KEY3, `0x10` CTRL (bit0 GO, bit1 FLUSH) |

## Tools

| Use | Tool |
| --- | --- |
| Simulation | Vivado xsim (Questa if licensed) |
| Golden model | Python (PyCryptodome) + tiny-AES C via DPI |
| Synthesis, integration | Vivado, Vitis |
| Hardware debug | JTAG, ILA |

## Deadline

Finished and tested on the board on **Dec 13, 2026**.
