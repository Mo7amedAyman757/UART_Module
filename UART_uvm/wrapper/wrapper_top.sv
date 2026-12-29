module wrapper_top ();
import uvm_pkg::*;
import wrapper_test_pkg::*;
`include "uvm_macros.svh"

    bit clk;

    initial begin
        forever #10 clk = ~clk; // 50MHz, must match CLK_FREQ
    end

    // drives the DUT (active)
    wrapper_if wrapper_vif(clk);

    // observe the internal modules (passive)
    baudrate_if baudrate_vif(clk);
    TX_if       tx_vif(clk);
    RX_if       rx_vif(clk);
    fifo_if     tx_fifo_vif(clk);
    fifo_if     rx_fifo_vif(clk);

    uart_wrapper #(.CLK_FREQ(wrapper_vif.CLK_FREQ), .BAUD_RATE(wrapper_vif.BAUD_RATE),
                .DBITS(wrapper_vif.DBITS), .SB_TICK(wrapper_vif.SB_TICK),
                .FIFO_WIDTH(wrapper_vif.FIFO_WIDTH), .FIFO_DEPTH(wrapper_vif.FIFO_DEPTH))
    dut(
        wrapper_vif.clk, 
        wrapper_vif.rst_n,
    
        /// rx
        wrapper_vif.rx, 
        wrapper_vif.rd_uart,
        wrapper_vif.r_data, 
        wrapper_vif.rx_empty, 
        wrapper_vif.rx_full,
        wrapper_vif.rx_underflow, 
        wrapper_vif.rx_overflow,

        // tx
        wrapper_vif.w_data, 
        wrapper_vif.wr_uart,
        wrapper_vif.tx_full, 
        wrapper_vif.tx,
        wrapper_vif.tx_done_tick,
        wrapper_vif.tx_underflow, 
        wrapper_vif.tx_overflow,

        // baudrate
        wrapper_vif.baud_en
    );

    // baudrate
    assign baudrate_vif.rst_n = dut.u_baud.rst_n;
    assign baudrate_vif.en    = dut.u_baud.en;
    assign baudrate_vif.tick  = dut.u_baud.tick;

    // TX fsm
    assign tx_vif.rst_n        = dut.u_tx.rst_n;
    assign tx_vif.s_tick       = dut.u_tx.s_tick;
    assign tx_vif.tx_din       = dut.u_tx.tx_din;
    assign tx_vif.tx_start     = dut.u_tx.tx_start;
    assign tx_vif.tx_done_tick = dut.u_tx.tx_done_tick;
    assign tx_vif.tx_rd = dut.u_tx.tx_rd;
    assign tx_vif.tx           = dut.u_tx.tx;

    // RX fsm
    assign rx_vif.rst_n        = dut.u_rx.rst_n;
    assign rx_vif.rx           = dut.u_rx.rx;
    assign rx_vif.s_tick       = dut.u_rx.s_tick;
    assign rx_vif.rx_dout      = dut.u_rx.rx_dout;
    assign rx_vif.rx_done_tick = dut.u_rx.rx_done_tick;

    // TX fifo
    assign tx_fifo_vif.rst_n     = dut.tx_fifo.rst_n;
    assign tx_fifo_vif.wr_en     = dut.tx_fifo.wr_en;
    assign tx_fifo_vif.rd_en     = dut.tx_fifo.rd_en;
    assign tx_fifo_vif.data_in   = dut.tx_fifo.data_in;
    assign tx_fifo_vif.full      = dut.tx_fifo.full;
    assign tx_fifo_vif.empty     = dut.tx_fifo.empty;
    assign tx_fifo_vif.overflow  = dut.tx_fifo.overflow;
    assign tx_fifo_vif.underflow = dut.tx_fifo.underflow;
    assign tx_fifo_vif.data_out  = dut.tx_fifo.data_out;

    // RX fifo
    assign rx_fifo_vif.rst_n     = dut.rx_fifo.rst_n;
    assign rx_fifo_vif.wr_en     = dut.rx_fifo.wr_en;
    assign rx_fifo_vif.rd_en     = dut.rx_fifo.rd_en;
    assign rx_fifo_vif.data_in   = dut.rx_fifo.data_in;
    assign rx_fifo_vif.full      = dut.rx_fifo.full;
    assign rx_fifo_vif.empty     = dut.rx_fifo.empty;
    assign rx_fifo_vif.overflow  = dut.rx_fifo.overflow;
    assign rx_fifo_vif.underflow = dut.rx_fifo.underflow;
    assign rx_fifo_vif.data_out  = dut.rx_fifo.data_out;

    initial begin
        uvm_config_db#(virtual wrapper_if)::set(null,"uvm_test_top","WRAPPER_VIF",wrapper_vif);
        uvm_config_db#(virtual baudrate_if)::set(null,"uvm_test_top","BRATE_VIF",baudrate_vif);
        uvm_config_db#(virtual TX_if)::set(null,"uvm_test_top","TX_VIF",tx_vif);
        uvm_config_db#(virtual RX_if)::set(null,"uvm_test_top","RX_VIF",rx_vif);
        uvm_config_db#(virtual fifo_if)::set(null,"uvm_test_top","TX_FIFO_VIF",tx_fifo_vif);
        uvm_config_db#(virtual fifo_if)::set(null,"uvm_test_top","RX_FIFO_VIF",rx_fifo_vif);
        run_test("wrapper_test");
    end
endmodule