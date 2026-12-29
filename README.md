# UART FIFO

UART design with a UVM testbench. This README currently documents the **transmitter (TX)**.

> **TODO:** add the FIFO, RX, baud generator and top-level modules.

## 1. Design

### Files
| File | Description |
|---|---|
| `TX_fsm.v` | UART transmitter state machine |
| `TX_if.sv` | Interface between the testbench and the DUT |

### Parameters
| Name | Default | Meaning |
|---|---|---|
| `DBITS` | 8 | Data bits per frame. The internal registers are sized for 8. |
| `SB_TICK` | 16 | Ticks in the stop bit. The 4-bit tick counter limits it to 16. |

### Ports
| Port | Direction | Meaning |
|---|---|---|
| `clk` | in | System clock |
| `rst_n` | in | Asynchronous reset, active low |
| `s_tick` | in | Oversampling tick, 16 per bit |
| `tx_din` | in | Byte to send |
| `tx_start` | in | Starts a frame when the FSM is idle |
| `tx_done_tick` | out | One-clock pulse on the last stop tick |
| `tx` | out | Serial line, idles high |

### State machine
```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> START: tx_start
    START --> DATA: 16 ticks
    DATA --> STOP: 8 bits sent
    STOP --> IDLE: SB_TICK ticks / tx_done_tick
```

Frame: 1 start bit (0), 8 data bits (LSB first), 1 stop bit (1), with no parity. A frame takes 160 ticks. `tx` is registered, so it follows the state by one clock.

## 2. UVM testbench

```text
TX_test
└── TX_env
    ├── TX_agent
    │   ├── TX_sequencer
    │   ├── TX_driver   ──► TX_if ──► TX_fsm
    │   └── TX_monitor  ◄── TX_if
    ├── TX_scoreboard   ◄── agent analysis port
    └── TX_coverage     ◄── agent analysis port
```

| File | Role |
|---|---|
| `TX_test.sv` | Gets the virtual interface, builds the env, runs the sequences |
| `TX_env.sv` | Creates and connects the agent, scoreboard and coverage |
| `TX_config.sv` | Holds the virtual interface and `is_active` (not used yet) |
| `TX_agent.sv` | Contains the sequencer, driver and monitor |
| `TX_sequencer.sv` | Passes items from sequences to the driver |
| `TX_driver.sv` | Drives reset, `tx_start`, `tx_din` and `s_tick` |
| `TX_monitor.sv` | Samples the interface on each falling clock edge |
| `TX_scoreboard.sv` | Reference model that checks `tx` and `tx_done_tick` |
| `TX_coverage.sv` | Covergroup on the interface signals |
| `TX_seqitem.sv` | Transaction fields |
| `TX_sequence.sv` | Reset and frame sequences |

### Test flow
1. `TX_reset_sequence` resets the DUT.
2. `TX_frame_sequence` sends `55, 00, FF, 55, AA, 01, 0F, F0` (hex).
3. The test waits 20 clocks and ends.

The driver sends a one-clock `tx_start` pulse, then generates `s_tick` until `tx_done_tick`. The top module must not drive `s_tick`.

## 3. Running

Compile in this order, after the UVM library:

1. `TX_fsm.v`, `TX_if.sv`
2. `TX_config.sv`, `TX_seqitem.sv`
3. `TX_sequence.sv`, `TX_sequencer.sv`, `TX_driver.sv`, `TX_monitor.sv`
4. `TX_agent.sv`, `TX_scoreboard.sv`, `TX_coverage.sv`
5. `TX_env.sv`, `TX_test.sv`
6. Top module

> **TODO:** add the top module name and your simulator commands.

The top module must put the interface in the config database under the key `TX_VIF` and run `TX_test`.

## 4. Known limitations and next steps
- The scoreboard reports only the last transmitted byte. Store every byte in a queue and compare it with the accepted bytes.
- `tx_din` coverage has 256 bins, but the frame sequence uses only 7 distinct values. Add a random sequence.
- No test sends `tx_start` while a frame is in progress, or resets during a frame.
- Add assertions for reset, start, line levels, `tx_done_tick` and frame length.
