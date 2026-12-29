interface RX_if(input clk);
    
    parameter DBITS = 8;
    parameter SBIT_TICK = 16;
    logic rst_n;
    logic rx;
    logic s_tick;
    logic [DBITS-1:0] rx_dout;
    logic rx_done_tick;

endinterface //RX_if(input clk)
