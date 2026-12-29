# UART with TX and RX FIFOs

A UART transmitter and receiver, each buffered by a FIFO, verified with UVM. Each submodule is verified on its own first, then the whole design is verified through a wrapper testbench.

## 1. Design

```mermaid
flowchart LR
    w[w_data, wr_uart] --> TXF[tx_fifo]
    TXF -- "data_out → tx_din" --> TX[u_tx: TX_fsm]
    TXF -- "!empty → tx_start" --> TX
    TX -- "tx_rd → rd_en" --> TXF
    TX --> tx[tx]
    BR[u_baud: baudrate] -- "tick → s_tick" --> TX
    BR -- "tick → s_tick" --> RX
    rx[rx] --> RX[u_rx: RX_fsm]
    RX -- "rx_dout → data_in" --> RXF[rx_fifo]
    RX -- "rx_done_tick → wr_en" --> RXF
    rd[rd_uart] --> RXF
    RXF --> r[r_data]
```

| Instance | Module | Function |
|---|---|---|
| `u_baud` | `baudrate` | Generates the oversampling tick while `baud_en` is high |
| `tx_fifo` | `fifo` | Holds bytes waiting to be sent |
| `u_tx` | `TX_fsm` | Serializes a byte onto `tx` |
| `u_rx` | `RX_fsm` | Deserializes `rx` into a byte |
| `rx_fifo` | `fifo` | Holds received bytes until they are read |

`clk` and `rst_n` (active low) go to all five instances.

### Top-level ports
| Port | Direction | Meaning |
|---|---|---|
| `clk`, `rst_n` | in | Clock and reset |
| `baud_en` | in | Enables the baud rate generator |
| `w_data[7:0]`, `wr_uart` | in | Byte and write strobe for the TX FIFO |
| `rd_uart` | in | Read strobe for the RX FIFO |
| `rx` | in | Serial input |
| `tx` | out | Serial output |
| `r_data[7:0]` | out | RX FIFO read data |
| `tx_full`, `tx_overflow`, `tx_underflow` | out | TX FIFO status |
| `rx_full`, `rx_empty`, `rx_overflow`, `rx_underflow` | out | RX FIFO status |

### Data flow
- **Transmit:** `wr_uart` pushes `w_data` into `tx_fifo`. While the FIFO is not empty, `tx_start` is high. `TX_fsm` takes the byte and pops the FIFO with `tx_rd`.
- **Receive:** `RX_fsm` pulses `rx_done_tick`, which writes `rx_dout` into `rx_fifo`. The write takes effect on the clock edge after the pulse rises. `rd_uart` pops the byte.

### Transmitter (`TX_fsm`)
| Name | Default | Meaning |
|---|---|---|
| `DBITS` | 8 | Data bits per frame. The internal registers are sized for 8. |
| `SB_TICK` | 16 | Ticks in the stop bit. The 4-bit tick counter limits it to 16. |

Ports: `clk`, `rst_n`, `s_tick`, `tx_din`, `tx_start` in; `tx`, `tx_rd` out.

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> START: tx_start
    START --> DATA: 16 ticks
    DATA --> STOP: 8 bits sent
    STOP --> IDLE: SB_TICK ticks / tx_done_tick
```

Frame: 1 start bit (0), 8 data bits (LSB first), 1 stop bit (1), with no parity. A frame takes 160 ticks. `tx` is registered, so it follows the state by one clock.

### Receiver (`RX_fsm`)
| Port | Direction | Meaning |
|---|---|---|
| `clk`, `rst_n` | in | System clock and active-low reset |
| `s_tick` | in | Oversampling tick, 16 per bit |
| `rx` | in | Serial line, idles high |
| `rx_dout[7:0]` | out | Received byte |
| `rx_done_tick` | out | One-clock pulse when a byte is complete |

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> START: rx goes low
    START --> DATA: middle of start bit
    DATA --> STOP: 8 bits sampled
    STOP --> IDLE: stop bit time over / rx_done_tick
```

The receiver waits for the start bit, moves to its middle, then samples one data bit every 16 ticks, LSB first. Sampling mid-bit tolerates small baud rate differences between the two ends.

### Baud rate generator (`baudrate`)
| Port | Direction | Meaning |
|---|---|---|
| `clk`, `rst_n` | in | System clock and active-low reset |
| `en` | in | Enables tick generation (`baud_en` at the top level) |
| `tick` | out | Oversampling tick shared by TX and RX |

A counter divides `clk` to produce a one-clock `tick` at 16 times the baud rate. The divisor is about `CLK_FREQ / (16 × BAUD_RATE)`.

### FIFO (`fifo`)
The same module is used twice, as `tx_fifo` and `rx_fifo`. It is 8 bits wide and 8 entries deep.

| Port | Direction | Meaning |
|---|---|---|
| `clk`, `rst_n` | in | System clock and active-low reset |
| `wr_en`, `data_in[7:0]` | in | Write strobe and write data |
| `rd_en` | in | Read strobe |
| `data_out[7:0]` | out | Read data |
| `full`, `empty` | out | Fill status |
| `overflow` | out | Flags a write while full |
| `underflow` | out | Flags a read while empty |

Bytes leave in the order they arrive. A write is taken on the rising edge that samples `wr_en` high, and `empty` drops after that edge.

## 2. Verification strategy

1. **Block level:** each submodule has its own UVM environment with an **active** agent that drives the block directly, plus a monitor, scoreboard and coverage.
2. **Wrapper level:** the same submodule environments are reused inside `wrapper_env`, with their agents **passive**. Only the wrapper agent drives. Its stimulus enters through the top-level ports and reaches each submodule through the design, while the passive monitors collect data for that block's scoreboard and coverage.

```mermaid
flowchart TB
    subgraph wrapper_env
        WA[Wrapper agent: active]
        B[baud_envn: passive]
        T[TX_envn: passive]
        R[RX_envn: passive]
        FT[fifo_tx_envn: passive]
        FR[fifo_rx_envn: passive]
    end
    WA -- drives --> DUT[DUT top level]
    DUT -. monitored .-> B & T & R & FT & FR
```

| Block | Block-level focus | Wrapper interface key |
|---|---|---|
| Baud rate generator | Tick generation and enable | `BRATE_VIF` |
| TX FSM | Frame format and `tx` line | `TX_VIF` |
| RX FSM | Sampling and received byte | `RX_VIF` |
| TX FIFO | Data order and status flags | `TX_FIFO_VIF` |
| RX FIFO | Data order and status flags | `RX_FIFO_VIF` |
| Wrapper | End-to-end TX, RX and full duplex | `WRAPPER_VIF` |

## 3. Block-level testbench: TX

Other blocks follow the same approach.

> **TODO:** add the file lists and test flows for the FIFO, RX and baud rate testbenches.

| File | Role |
|---|---|
| `TX_test.sv` | Gets the virtual interface, builds the env, runs the sequences |
| `TX_env.sv` | Creates and connects the agent, scoreboard and coverage |
| `TX_config.sv` | Holds the virtual interface and `is_active` |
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

The testbench also includes a random sequence, `tx_start` sent during a frame, and reset during a frame. The scoreboard queues every byte and compares it with the accepted bytes.

The driver sends a one-clock `tx_start` pulse, then generates `s_tick` until `tx_done_tick`. The top module must not drive `s_tick`.

### Compile order
1. `TX_fsm.v`, `TX_if.sv`
2. `TX_config.sv`, `TX_seqitem.sv`
3. `TX_sequence.sv`, `TX_sequencer.sv`, `TX_driver.sv`, `TX_monitor.sv`
4. `TX_agent.sv`, `TX_scoreboard.sv`, `TX_coverage.sv`
5. `TX_env.sv`, `TX_test.sv`
6. Top module

> **TODO:** add the top module name and your simulator commands.

The top module must put the interface in the config database under the key `TX_VIF` and run `TX_test`.

## 4. Block-level testbench: RX

Other blocks follow the same approach.

| File | Role |
|---|---|
| `RX_test.sv` | Gets the virtual interface, builds the env, runs the sequences |
| `RX_env.sv` | Creates and connects the agent, scoreboard and coverage |
| `RX_config.sv` | Holds the virtual interface and `is_active` |
| `RX_agent.sv` | Contains the sequencer, driver and monitor |
| `RX_sequencer.sv` | Passes items from sequences to the driver |
| `RX_driver.sv` | Drives reset, `rx_din` and `s_tick` |
| `RX_monitor.sv` | Samples the interface on each falling clock edge |
| `RX_scoreboard.sv` | Reference model that checks `rx` and `rx_done_tick` |
| `RX_coverage.sv` | Covergroup on the interface signals |
| `RX_seqitem.sv` | Transaction fields |
| `RX_sequence.sv` | Reset and frame sequences |

### Test flow
1. `RX_reset_sequence` resets the DUT.
2. `RX_frame_sequence` sends `55, 00, FF, 55, AA, 01, 0F, F0` (hex).
3. The test waits 20 clocks and ends.

The testbench also includes a random sequence, sent during a frame, and reset during a frame. The scoreboard queues every byte and compares it with the accepted bytes.

### Compile order
1. `RX_fsm.v`, `RX_if.sv`
2. `RX_config.sv`, `RX_seqitem.sv`
3. `RX_sequence.sv`, `RX_sequencer.sv`, `RX_driver.sv`, `RX_monitor.sv`
4. `RX_agent.sv`, `RX_scoreboard.sv`, `RX_coverage.sv`
5. `RX_env.sv`, `RX_test.sv`
6. Top module

The top module must put the interface in the config database under the key `RX_VIF` and run `RX_test`.

## 4. Wrapper testbench

`wrapper_test` gets the six virtual interfaces and hands each configuration to its environment. It then runs these sequences on the wrapper sequencer:

| Order | Sequence | What it does |
|---|---|---|
| 1 | `wrapper_reset_sequence` | Resets the design |
| 2 | `wrapper_corner_tx_sequence` | Writes 8 corner bytes to TX |
| 3 | `wrapper_corner_rx_sequence` | Sends 8 frames on `rx` without reading, to fill the RX FIFO |
| 4 | `wrapper_rx_sequence` | Reads the 8 bytes back |
| 5 | `wrapper_tx_sequence` | Writes 20 to 50 random bytes |
| 6 | `wrapper_duplex_sequence` | 12 to 16 items, each writing TX, sending an RX frame and reading it |

The driver waits while `tx_full` is high before writing. In duplex, it reads after the frame has been received, while TX runs in parallel. After the TX tests, `wait_tx_done()` waits for the TX FIFO to empty and the last frame to finish.

## 5. Planned feature
- SystemVerilog assertions for each submodule, then for the wrapper connections, attached with `bind`.
