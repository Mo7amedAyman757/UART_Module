onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /RX_top/dut/clk
add wave -noupdate /RX_top/dut/rst_n
add wave -noupdate -divider {State Register}
add wave -noupdate /RX_top/dut/state_reg
add wave -noupdate /RX_top/dut/state_next
add wave -noupdate /RX_top/dut/s_reg
add wave -noupdate /RX_top/dut/s_next
add wave -noupdate /RX_top/dut/nbit_reg
add wave -noupdate /RX_top/dut/nbit_next
add wave -noupdate /RX_top/dut/b_reg
add wave -noupdate /RX_top/dut/b_next
add wave -noupdate -divider input
add wave -noupdate /RX_top/dut/s_tick
add wave -noupdate /RX_top/dut/rx
add wave -noupdate -divider Output
add wave -noupdate /RX_top/dut/rx_dout
add wave -noupdate /RX_top/dut/rx_done_tick
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {2818 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 226
configure wave -valuecolwidth 64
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
WaveRestoreZoom {0 ns} {27227 ns}
