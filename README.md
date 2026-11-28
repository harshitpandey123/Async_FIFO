# 32-bit Asynchronous FIFO (Verilog)

A parameterised asynchronous FIFO for safe data transfer between two
clock domains (clock domain crossing, CDC). Written in Verilog and
simulated in Xilinx Vivado.

## Features
- Separate write and read clocks (wclk, rclk)
- Dual-port RAM storage, 4 words x 32 bits
- Gray-coded read and write pointers (6 bits)
- Two-stage flip-flop synchronizers for pointer crossing
- Full and empty flag generation
- Parameterised data width and depth

## How it works
- The write pointer is converted to Gray code and passed through a
  two-flop synchronizer into the read clock domain. The read pointer
  does the same in the other direction.
- Gray code changes only one bit at a time, so a pointer sampled
  mid-change is off by at most one position, not a wrong value.
- empty: read pointer equals the synchronised write pointer.
- full: write pointer equals the synchronised read pointer with the
  top two bits inverted.

## Waveform
![Write operation then read operation](output.png)
Write Pointer checks Full flag and Read Pointer checks Empty Flag, then both works simultaneously.

## Files
| File | Description |
|---|---|
| async_fifo.v | FIFO design |
| Testbench.v | Testbench with different write/read clocks |
| Output.png | Simulation waveform |

## Tools
Verilog HDL, Xilinx Vivado 2025.2
