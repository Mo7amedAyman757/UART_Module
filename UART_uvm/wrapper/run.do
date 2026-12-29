# do run.do                      -> reset only
# do run.do wrapper_tx_test      -> TX
# do run.do wrapper_rx_test      -> RX
# do run.do wrapper_duplex_test  -> TX and RX together
if {$argc > 0} {set TEST $1} else {set TEST wrapper_test}

vlib work

vlog -sv +define+SIM +cover=bcesf -f src_files.list

vsim work.wrapper_top -voptargs=+acc -classdebug -uvmcontrol=all +UVM_TESTNAME=$TEST -coverage

do wave.do

run -all

coverage save wrapper_coverage.ucdb

vcover report wrapper_coverage.ucdb -details -annotate -all -output coverage_rpt.txt 