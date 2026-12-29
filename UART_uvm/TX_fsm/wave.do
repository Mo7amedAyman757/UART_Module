onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider input
add wave -noupdate /TX_top/dut/clk
add wave -noupdate /TX_top/dut/rst_n
add wave -noupdate /TX_top/dut/tx_din
add wave -noupdate /TX_top/dut/tx_start
add wave -noupdate /TX_top/dut/s_tick
add wave -noupdate -divider {internal registers}
add wave -noupdate /TX_top/dut/state_reg
add wave -noupdate /TX_top/dut/state_next
add wave -noupdate /TX_top/dut/s_reg
add wave -noupdate /TX_top/dut/s_next
add wave -noupdate /TX_top/dut/nbits_reg
add wave -noupdate /TX_top/dut/nbits_next
add wave -noupdate /TX_top/dut/b_reg
add wave -noupdate /TX_top/dut/b_next
add wave -noupdate /TX_top/dut/tx_reg
add wave -noupdate /TX_top/dut/tx_next
add wave -noupdate -divider output
add wave -noupdate /TX_top/dut/tx
add wave -noupdate /TX_top/dut/tx_rd
add wave -noupdate /TX_top/dut/tx_done_tick
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {63 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 194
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
WaveRestoreZoom {0 ns} {326 ns}
