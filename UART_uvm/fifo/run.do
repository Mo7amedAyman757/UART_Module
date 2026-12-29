vlib work

vlog -sv +define+SIM +cover=bcesf -f src_file.list

vsim work.fifo_top -voptargs=+acc -classdebug -uvmcontrol=all +UVM_TESTNAME=FIFO_test -coverage

do wave.do

run -all

coverage save FIFO_coverage.ucdb

vcover report FIFO_coverage.ucdb -details -annotate -all -output coverage_rpt.txt 