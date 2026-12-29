interface wrapper_if(input clk);
    
    parameter  CLK_FREQ  = 50_000_000, 
                BAUD_RATE = 9600,DBITS = 8, SB_TICK = 16,
                FIFO_WIDTH = 8, FIFO_DEPTH = 8;

    logic rst_n;
    
    /// rx
    logic rx; 
    logic rd_uart;
    logic  [7:0] r_data; 
    logic  rx_empty, rx_full;
    logic  rx_underflow, rx_overflow;

    // tx
    logic [7:0] w_data; 
    logic wr_uart;
    logic tx_full; 
    logic tx;
    logic tx_done_tick;
    logic  tx_underflow, tx_overflow;

    // baudrate
    logic baud_en;

endinterface //wrapper_if