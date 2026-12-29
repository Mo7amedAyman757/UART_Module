vlib work

vlog -sv +define+SIM +cover=bcesf -f src_files.list

vsim work.TX_top -voptargs=+acc -classdebug -uvmcontrol=all +UVM_TESTNAME=TX_test -coverage

do wave.do

run -all

coverage save TX_coverage.ucdb

vcover report TX_coverage.ucdb -details -annotate -all -output coverage_rpt.txt 