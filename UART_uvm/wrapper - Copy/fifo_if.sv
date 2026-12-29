interface fifo_if(input logic clk);
    
    parameter FIFO_WIDTH = 8;
    parameter FIFO_DEPTH = 8;

    logic rst_n;
    logic wr_en;
    logic rd_en;
    logic [FIFO_WIDTH-1:0] data_in;
    logic full;
    logic empty;
    logic overflow, underflow;
    logic [FIFO_WIDTH-1:0] data_out;

    modport fifo_sva(
        input clk, rst_n, wr_en, rd_en, data_in,
        output full, empty, overflow, underflow, data_out
    );
    
endinterface //fifo_if