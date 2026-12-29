module TX_top ();
import uvm_pkg::*;
`include "uvm_macros.svh"
import TX_test_pkg::*;

    bit clk;

    initial begin
        forever #10 clk = ~clk; // the clk = 50MHZ so the period = 20ns
    end
    
    TX_if TX_vif(clk);

    TX_fsm #(.DBITS(TX_vif.DBITS), .SB_TICK(TX_vif.S_TICK))
    dut(
        TX_vif.clk,
        TX_vif.rst_n,
        TX_vif.s_tick,
        TX_vif.tx_din,
        TX_vif.tx_start,
        TX_vif.tx_done_tick,
        TX_vif.tx_rd,
        TX_vif.tx
    );
    // localparam integer TICK_DIV = 16;

    // initial begin
    //     TX_vif.s_tick = 1'b0;
    //     forever begin
    //         repeat (TICK_DIV) @(posedge clk);
    //         TX_vif.s_tick = 1'b1;
    //         @(posedge clk);
    //         TX_vif.s_tick = 1'b0;
    //     end
    // end
    
    initial begin
        uvm_config_db#(virtual TX_if)::set(null,"uvm_test_top","TX_VIF",TX_vif);
        run_test("TX_test");
    end
endmodule