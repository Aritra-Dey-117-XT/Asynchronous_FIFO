# Asynchronous FIFO Design

A parameterized Asynchronous FIFO designed using **Verilog HDL** to enable reliable data transfer between independent clock domains using Gray-code pointer synchronization and dual-flop synchronizers.

## Features
- Independent read and write clock domains
- Binary read/write pointers with Gray-code conversion
- Two-stage synchronizers for safe clock-domain crossing (CDC)
- Full and empty condition detection
- Parameterized FIFO depth and data width
- Separate read, write and memory control modules
- Protection against writes when full and reads when empty
- Concurrent read and write operations
- Verification of FIFO full and empty conditions

## Project Structure

```text
Asynchronous_FIFO/
├── RTL/
│   ├── Async_FIFO_TOP.v
│   ├── FIFO_MEM_CTRL.v
│   ├── FIFO_READ_CTRL.v
│   ├── FIFO_WRITE_CTRL.v
│   └── DF_SYNC.v
│
├── TB/
│   ├── Async_FIFO_TB.v
│   └── fifo_wrt_stim.txt
│
└── simulation/
    ├── Async_FIFO.vcd
    ├── simulation_results.txt
    ├── waveforms.do
    ├── waveforms.pdf
    └── waveforms.png
```

## Module Description

- **ASYNC_FIFO_TOP:** Integrates the memory, read/write controllers and synchronizers.
- **FIFO_WRITE_CTRL:** Manages the write pointer, Gray-code conversion and full condition detection.
- **FIFO_READ_CTRL:** Manages the read pointer, Gray-code conversion and empty condition detection.
- **FIFO_MEM_CTRL:** Handles FIFO memory storage and read/write operations.
- **DF_SYNC:** Implements two-stage synchronization of Gray-coded pointers between clock domains.

## Default Parameters

| Parameter | Value |
|---|---:|
| Address Size | 3 |
| Data Width | 8 |
| FIFO Depth | 8 |
| Pointer Width | 4 |

## Simulation

- **HDL:** Verilog
- **Simulator:** ModelSim
- **Write Clock Period:** 50 ns
- **Read Clock Period:** 100 ns
- **Clock Domains:** Independent read and write clocks with different frequencies.
- **Stimulus:** Hexadecimal input data loaded from a text file.
- **Verification:** Read-data comparison, concurrent read/write operations, and full/empty boundary-condition testing.
- **Overflow Protection:** Verifies that write requests are rejected when the FIFO is full.
- **Underflow Protection:** Verifies that read requests are rejected when the FIFO is empty.

## Simulation Waveforms

The following waveform illustrates asynchronous FIFO operation, including independent clocks, data transfer, pointer updates and full/empty status flags.

![Asynchronous FIFO Simulation Waveforms](simulation/waveforms.png)

## Tools & Technologies

Verilog HDL | RTL Design | Asynchronous FIFO | Clock Domain Crossing (CDC) | Gray Code | ModelSim | Digital Design
