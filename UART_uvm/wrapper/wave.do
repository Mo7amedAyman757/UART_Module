onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider WRAPPER
add wave -noupdate /wrapper_top/wrapper_vif/clk
add wave -noupdate /wrapper_top/wrapper_vif/rst_n
add wave -noupdate /wrapper_top/wrapper_vif/rx
add wave -noupdate /wrapper_top/wrapper_vif/rd_uart
add wave -noupdate /wrapper_top/wrapper_vif/r_data
add wave -noupdate /wrapper_top/wrapper_vif/rx_empty
add wave -noupdate /wrapper_top/wrapper_vif/rx_full
add wave -noupdate /wrapper_top/wrapper_vif/rx_underflow
add wave -noupdate /wrapper_top/wrapper_vif/rx_overflow
add wave -noupdate /wrapper_top/wrapper_vif/w_data
add wave -noupdate /wrapper_top/wrapper_vif/wr_uart
add wave -noupdate /wrapper_top/wrapper_vif/tx_full
add wave -noupdate /wrapper_top/wrapper_vif/tx
add wave -noupdate /wrapper_top/wrapper_vif/tx_done_tick
add wave -noupdate /wrapper_top/wrapper_vif/tx_underflow
add wave -noupdate /wrapper_top/wrapper_vif/tx_overflow
add wave -noupdate /wrapper_top/wrapper_vif/baud_en
add wave -noupdate -divider BAUDRATE
add wave -noupdate /wrapper_top/baudrate_vif/clk
add wave -noupdate /wrapper_top/baudrate_vif/rst_n
add wave -noupdate /wrapper_top/baudrate_vif/en
add wave -noupdate /wrapper_top/baudrate_vif/tick
add wave -noupdate -divider TX_FSM
add wave -noupdate /wrapper_top/tx_vif/clk
add wave -noupdate /wrapper_top/tx_vif/rst_n
add wave -noupdate /wrapper_top/tx_vif/s_tick
add wave -noupdate /wrapper_top/tx_vif/tx_din
add wave -noupdate /wrapper_top/tx_vif/tx_start
add wave -noupdate /wrapper_top/dut/u_tx/state_next
add wave -noupdate /wrapper_top/dut/u_tx/state_reg
add wave -noupdate /wrapper_top/dut/u_tx/b_next
add wave -noupdate /wrapper_top/dut/u_tx/b_reg
add wave -noupdate /wrapper_top/tx_vif/tx_done_tick
add wave -noupdate /wrapper_top/tx_vif/tx_rd
add wave -noupdate /wrapper_top/tx_vif/tx
add wave -noupdate -divider TX_FIFO
add wave -noupdate /wrapper_top/tx_fifo_vif/clk
add wave -noupdate /wrapper_top/tx_fifo_vif/rst_n
add wave -noupdate /wrapper_top/tx_fifo_vif/wr_en
add wave -noupdate /wrapper_top/tx_fifo_vif/rd_en
add wave -noupdate /wrapper_top/tx_fifo_vif/data_in
add wave -noupdate /wrapper_top/dut/tx_fifo/fifo_mem
add wave -noupdate /wrapper_top/tx_fifo_vif/full
add wave -noupdate /wrapper_top/tx_fifo_vif/empty
add wave -noupdate /wrapper_top/tx_fifo_vif/overflow
add wave -noupdate /wrapper_top/tx_fifo_vif/underflow
add wave -noupdate /wrapper_top/tx_fifo_vif/data_out
add wave -noupdate -divider RX_FSM
add wave -noupdate /wrapper_top/rx_vif/clk
add wave -noupdate /wrapper_top/rx_vif/rst_n
add wave -noupdate /wrapper_top/rx_vif/rx
add wave -noupdate /wrapper_top/rx_vif/s_tick
add wave -noupdate /wrapper_top/rx_vif/rx_dout
add wave -noupdate /wrapper_top/rx_vif/rx_done_tick
add wave -noupdate -divider RX_FIFO
add wave -noupdate /wrapper_top/rx_fifo_vif/clk
add wave -noupdate /wrapper_top/rx_fifo_vif/rst_n
add wave -noupdate /wrapper_top/rx_fifo_vif/wr_en
add wave -noupdate /wrapper_top/rx_fifo_vif/rd_en
add wave -noupdate /wrapper_top/rx_fifo_vif/data_in
add wave -noupdate /wrapper_top/dut/rx_fifo/fifo_mem
add wave -noupdate /wrapper_top/rx_fifo_vif/full
add wave -noupdate /wrapper_top/rx_fifo_vif/empty
add wave -noupdate /wrapper_top/rx_fifo_vif/overflow
add wave -noupdate /wrapper_top/rx_fifo_vif/underflow
add wave -noupdate /wrapper_top/rx_fifo_vif/data_out
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {8391338 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 253
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {8226711 ns} {8539253 ns}
