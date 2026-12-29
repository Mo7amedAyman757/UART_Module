vlib work

vlog -sv +define+SIM +cover=bcesf -f src_files.list

vsim work.RX_top -voptargs=+acc -classdebug -uvmcontrol=all +UVM_TESTNAME=RX_test -coverage

do wave.do

run -all

coverage save RX_coverage.ucdb

vcover report RX_coverage.ucdb -details -annotate -all -output coverage_rpt.txt 