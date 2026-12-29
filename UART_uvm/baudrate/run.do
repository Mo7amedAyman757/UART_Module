vlib work

vlog -sv +define+SIM +cover=bcesf -f src_file.list

vsim work.top -voptargs=+acc -classdebug -uvmcontrol=all +UVM_TESTNAME=baudrate_test -coverage

do wave.do
run -all

coverage save baudrate_coverage.ucdb

vcover report baudrate_coverage.ucdb -details -annotate -all -output coverage_rpt.txt 