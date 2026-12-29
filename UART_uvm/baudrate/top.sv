import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_test_pkg::*;
module top();
    
    bit clk;

    initial begin
        forever #4 clk = ~clk;
    end

    baudrate_if BR_vif(clk);

    baudrate #(.CLK_FREQ(BR_vif.CLK_FREQ), .BAUD_RATE(BR_vif.BAUD_RATE)) dut(
        clk,
        BR_vif.rst_n,
        BR_vif.en,
        BR_vif.tick
    );

    // module for assertions
    
    initial begin
        uvm_config_db#(virtual baudrate_if)::set(null,"uvm_test_top","BRATE_VIF",BR_vif);
        run_test("baudrate_test");
    end

endmodule