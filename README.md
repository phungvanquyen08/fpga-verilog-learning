# FPGA & Verilog Learning Projects

A curated collection of Verilog RTL designs and self-contained testbenches covering UART communication, Finite State Machines (FSM), and parameterized combinational arithmetic.

## Directory Structure

```text
.
├── adder_n/
│   ├── adderN.v                  # Parameterized N-bit ripple-carry adder (default N=8)
│   ├── full_adder.v              # 1-bit full adder building block
│   └── tb_adderN.v               # Self-checking testbench (N=4)
├── fsm/
│   ├── seq_101_mealy/            # Overlapping "101" sequence detector (Mealy FSM)
│   ├── start_run_done/           # 3-state controller with 10-cycle RUN counter
│   ├── traffic_light_timer/      # Tick-driven traffic light controller (G:5, Y:2, R:5)
│   ├── vending_200_mealy/        # 200-unit vending machine (Mealy FSM, 100/pulse)
│   ├── vending_200_moore/        # 200-unit vending machine (Moore FSM, 100/pulse)
│   └── vending_300_mealy/        # 300-unit vending machine (Mealy FSM, 100/pulse)
└── uart/
    ├── rtl/
    │   ├── baud_gen.v            # Parameterized baud-rate tick generator
    │   ├── UART_TX.v             # 8N1 UART transmitter
    │   ├── UART_RX.v             # 8N1 UART receiver with mid-bit start sampling
    │   └── UART_LOOPBACK.v       # Top-level RX -> TX loopback wrapper
    └── tb/
        ├── tb_UART_TX.v          # Transmitter testbench
        ├── tb_UART_RX.v          # Receiver testbench
        └── tb_UART_LOOPBACK.v    # End-to-end loopback testbench
```

## Prerequisites

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog` and `vvp`)
- [GTKWave](https://gtkwave.sourceforge.net/) (optional, for viewing `.vcd` waveforms)

## Running Simulations

Run any command below from the repository root:

### Parameterized N-bit Adder
```sh
iverilog -o adderN.vvp adder_n/full_adder.v adder_n/adderN.v adder_n/tb_adderN.v && vvp adderN.vvp
```

### Finite State Machines (FSM)
```sh
# 101 sequence detector (Mealy)
iverilog -o seq_101.vvp fsm/seq_101_mealy/seq_101_mealy.v fsm/seq_101_mealy/tb_seq_101_mealy.v && vvp seq_101.vvp

# Start-Run-Done controller
iverilog -o start_run_done.vvp fsm/start_run_done/start_run_done.v fsm/start_run_done/tb_start_run_done.v && vvp start_run_done.vvp

# Traffic light timer
iverilog -o traffic_light.vvp fsm/traffic_light_timer/traffic_light_timer.v fsm/traffic_light_timer/tb_traffic_light_timer.v && vvp traffic_light.vvp

# Vending machines
iverilog -o vending_200_mealy.vvp fsm/vending_200_mealy/vending_200_fsm.v fsm/vending_200_mealy/tb_vending_200_fsm.v && vvp vending_200_mealy.vvp
iverilog -o vending_200_moore.vvp fsm/vending_200_moore/vending_200_fsm_moore.v fsm/vending_200_moore/tb_vending_200_fsm_moore.v && vvp vending_200_moore.vvp
iverilog -o vending_300_mealy.vvp fsm/vending_300_mealy/vending_300_fsm.v fsm/vending_300_mealy/tb_vending_300_fsm.v && vvp vending_300_mealy.vvp
```

### UART (TX, RX, Loopback)
```sh
# UART TX
iverilog -o uart_tx.vvp uart/rtl/baud_gen.v uart/rtl/UART_TX.v uart/tb/tb_UART_TX.v && vvp uart_tx.vvp

# UART RX
iverilog -o uart_rx.vvp uart/rtl/UART_RX.v uart/tb/tb_UART_RX.v && vvp uart_rx.vvp

# UART Loopback
iverilog -o uart_loopback.vvp uart/rtl/baud_gen.v uart/rtl/UART_TX.v uart/rtl/UART_RX.v uart/rtl/UART_LOOPBACK.v uart/tb/tb_UART_LOOPBACK.v && vvp uart_loopback.vvp
```
