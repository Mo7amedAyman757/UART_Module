module RX_top ();
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_test_pkg::*;

    bit clk;

    initial begin
        forever #10 clk = ~clk;
    end
        
    RX_if RX_vif(clk);

    RX_fsm #(.DBITS(RX_vif.DBITS), .SB_TICK(RX_vif.SBIT_TICK)) dut(
        RX_vif.clk,
        RX_vif.rst_n,
        RX_vif.rx,
        RX_vif.s_tick,
        RX_vif.rx_dout,
        RX_vif.rx_done_tick
    );
    
    localparam integer TICK_DIV = 16;

    initial begin
        RX_vif.s_tick = 1'b0;
        forever begin
            repeat (TICK_DIV) @(posedge clk);
            RX_vif.s_tick <= 1'b1;
            @(posedge clk);
            RX_vif.s_tick <= 1'b0;
        end
    end

    initial begin
        uvm_config_db#(virtual RX_if)::set(uvm_root::get(),"uvm_test_top","RX_VIF",RX_vif);
        run_test("RX_test");
    end
endmodule