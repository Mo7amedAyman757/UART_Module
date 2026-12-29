interface baudrate_if(input logic clk);
    
    parameter CLK_FREQ = 50_000_000;
    parameter BAUD_RATE = 9600;
    
    logic rst_n;
    logic en;
    logic tick;

endinterface //baudrate_if