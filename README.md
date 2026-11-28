[README.md](https://github.com/user-attachments/files/35552289/README.md)
# SystemVerilog FIFO

A parameterized synchronous First-In, First-Out (FIFO) buffer implemented in SystemVerilog, with RTL verification and randomized testing.

## Overview

The FIFO stores data in arrival order and supports configurable data width and storage depth. The project demonstrates digital logic design, sequential circuits, and functional verification.

## Features

- Configurable data width and FIFO depth
- Read and write pointer management
- Full and empty status flags
- Overflow and underflow protection
- Simultaneous read and write handling
- Pointer wraparound

## Architecture

```mermaid
flowchart LR
    A[Write interface] --> B[Storage array]
    B --> C[Read interface]
    D[Write pointer] --> B
    E[Read pointer] --> B
    F[Occupancy counter] --> G[Full / Empty flags]
```

## Verification

The SystemVerilog testbench covers:

| Test | Result |
|---|---|
| Reset | Passed |
| Basic write and read | Passed |
| Full and empty conditions | Passed |
| Overflow and underflow | Passed |
| Simultaneous read and write | Passed |
| Pointer wraparound | Passed |
| Randomized testing — 1,000 cycles | Passed |

## Tools

- SystemVerilog — RTL and testbench
- Icarus Verilog — simulation
- Verilator — linting
- GTKWave — waveform inspection
- Linux / WSL — development environment

## Future improvements

- SystemVerilog Assertions (SVA)
- Functional coverage
- UVM-based verification
- Logic synthesis and timing analysis
- ASIC physical design and layout
