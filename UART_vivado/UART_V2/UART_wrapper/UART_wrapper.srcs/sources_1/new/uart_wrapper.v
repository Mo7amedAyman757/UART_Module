`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/22/2026 04:29:48 PM
// Design Name: 
// Module Name: uart_wrapper
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module uart_wrapper#(parameter  CLK_FREQ  = 50_000_000, 
                    BAUD_RATE = 9600,DBITS = 8, SB_TICK = 16,
                    FIFO_WIDTH = 8, FIFO_DEPTH = 8)(

    input clk, rst_n,
    
    // rx
    input rx, rd_uart,
    output [7:0] r_data, 
    output rx_empty, rx_full,
    output rx_underflow, rx_overflow,
    
    // tx
    input [7:0] w_data, 
    input wr_uart,
    output tx_full, tx,
    output tx_underflow, tx_overflow,

    // baudrate
    input baud_en
);

    // baudrate
    wire tick;
    
    // tx
    wire tx_empty, tx_done_tick;
    wire tx_rd;
    wire [7:0] tx_fifo_out;

    // rx
    wire [7:0] rx_fifo_in;
    wire rx_done_tick;

    baudrate #(.CLK_FREQ(CLK_FREQ), .BAUD_RATE(BAUD_RATE)) u_baud(
        .clk(clk),
        .rst_n(rst_n),
        .en(baud_en),
        .tick(tick)
    );

    fifo#(.FIFO_WIDTH(FIFO_WIDTH), .FIFO_DEPTH(FIFO_DEPTH)) tx_fifo(
        .clk(clk), 
        .rst_n(rst_n),
        .wr_en(wr_uart), 
        .rd_en(tx_rd),
        .data_in(w_data),
        .full(tx_full),
        .empty(tx_empty),
        .overflow(tx_overflow), 
        .underflow(tx_underflow),
        .data_out(tx_fifo_out)
    );

    TX_fsm #(.DBITS(DBITS), .SB_TICK(SB_TICK)) u_tx(
        .clk(clk), 
        .rst_n(rst_n),
        .s_tick(tick),
        .tx_din(tx_fifo_out),
        .tx_start(!tx_empty),
        .tx_done_tick(tx_done_tick),
        .tx_rd(tx_rd),
        .tx(tx)
    );

    RX_fsm #(.DBITS(DBITS), .SB_TICK(SB_TICK)) u_rx(
        .clk(clk), 
        .rst_n(rst_n),
        .rx(rx),
        .s_tick(tick),
        .rx_dout(rx_fifo_in),
        .rx_done_tick(rx_done_tick)
    );

    fifo#(.FIFO_WIDTH(FIFO_WIDTH), .FIFO_DEPTH(FIFO_DEPTH)) rx_fifo(
        .clk(clk), 
        .rst_n(rst_n),
        .wr_en(rx_done_tick), 
        .rd_en(rd_uart),
        .data_in(rx_fifo_in),
        .full(rx_full),
        .empty(rx_empty),
        .overflow(rx_overflow), 
        .underflow(rx_underflow),
        .data_out(r_data)
    );

endmodule