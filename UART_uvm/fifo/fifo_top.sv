module fifo_top();
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_test_pkg::*;
    
    bit clk;

    initial begin
        forever #4 clk = ~clk;
    end

    fifo_if fifoif (clk);

    fifo dut(
        fifoif.clk, 
        fifoif.rst_n,
        fifoif.wr_en, 
        fifoif.rd_en,
        fifoif.data_in,
        fifoif.full,
        fifoif.empty,
        fifoif.overflow, 
        fifoif.underflow,
        fifoif.data_out
    );

    initial begin
        uvm_config_db#(virtual fifo_if)::set(null,"uvm_test_top","FIFO_IF",fifoif);
        run_test("FIFO_test"); 
    end

endmodule