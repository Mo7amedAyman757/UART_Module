onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /fifo_top/dut/clk
add wave -noupdate /fifo_top/dut/rst_n
add wave -noupdate /fifo_top/dut/wr_en
add wave -noupdate /fifo_top/dut/rd_en
add wave -noupdate /fifo_top/dut/data_in
add wave -noupdate /fifo_top/dut/count
add wave -noupdate /fifo_top/dut/rd_ptr
add wave -noupdate /fifo_top/dut/wr_ptr
add wave -noupdate -expand /fifo_top/dut/fifo_mem
add wave -noupdate /fifo_top/dut/data_out
add wave -noupdate /fifo_top/dut/empty
add wave -noupdate /fifo_top/dut/full
add wave -noupdate /fifo_top/dut/overflow
add wave -noupdate /fifo_top/dut/underflow
add wave -noupdate /fifo_top/dut/assert__empty_detection
add wave -noupdate /fifo_top/dut/assert__full_detection
add wave -noupdate /fifo_top/dut/assert__overflow_detection
add wave -noupdate /fifo_top/dut/assert__reset_bahvior
add wave -noupdate /fifo_top/dut/assert__underflow_detection
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {65628 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 229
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
WaveRestoreZoom {63376 ns} {81019 ns}
