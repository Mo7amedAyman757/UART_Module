interface TX_if(input logic clk);
    
    parameter DBITS = 8;
    parameter S_TICK = 16;

    logic rst_n;
    logic s_tick;
    logic [DBITS-1:0] tx_din;
    logic tx_start;
    logic tx_done_tick;
    logic tx_rd;
    logic  tx;

endinterface //TX_if