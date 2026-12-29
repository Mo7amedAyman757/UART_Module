package wrapper_driver_pkg;
import uvm_pkg::*;
import wrapper_seqitem_pkg::*;
`include "uvm_macros.svh"
   
   class wrapper_driver extends uvm_driver#(wrapper_seqitem);
        `uvm_component_utils(wrapper_driver)
        
        virtual wrapper_if drv_wrp_vif;
        wrapper_seqitem drv_wrp_seqitem;

        task drive_reset();
            // idle values, so no X enters the DUT when reset is released
            drv_wrp_vif.rx      <= 1'b1;   // UART line idles high
            drv_wrp_vif.rd_uart <= 1'b0;
            drv_wrp_vif.wr_uart <= 1'b0;
            drv_wrp_vif.w_data  <= 8'h00;
            drv_wrp_vif.baud_en <= 1'b0;

            drv_wrp_vif.rst_n <= 1'b0;
            repeat (5) @(posedge drv_wrp_vif.clk);
            drv_wrp_vif.rst_n <= 1'b1;
            repeat (2) @(posedge drv_wrp_vif.clk);
        endtask

        // One item can write a TX byte, send an RX frame, or both at the same time.
        // rd_uart reads one byte from the RX FIFO afterwards.
        task drive_frame(wrapper_seqitem item);
            drv_wrp_vif.baud_en <= item.baud_en;
            fork
                if(item.wr_uart) drive_tx(item.w_data);
                if(item.rx_send) drive_rx(item.rx_data, item.rx_delay);
                if(item.rd_uart) read_rx();
            join
            
        endtask

        // Write one byte into the TX FIFO, waiting while it is full
        task drive_tx(bit [7:0] data);
            @(posedge drv_wrp_vif.clk iff !drv_wrp_vif.tx_full);
            drv_wrp_vif.wr_uart <= 1'b1;
            drv_wrp_vif.w_data  <= data;
            @(posedge drv_wrp_vif.clk);
            drv_wrp_vif.wr_uart <= 1'b0;
        endtask

        // Send one serial frame on rx: start, 8 data bits (LSB first), stop
        task drive_rx(bit [7:0] data, int unsigned delay);
            int unsigned clks_per_bit;
            clks_per_bit = drv_wrp_vif.CLK_FREQ / drv_wrp_vif.BAUD_RATE;
            repeat(delay) @(posedge drv_wrp_vif.clk);
            drv_wrp_vif.rx <= 1'b0;
            repeat(clks_per_bit) @(posedge drv_wrp_vif.clk);
            for(int i = 0; i < 8; i++) begin
                drv_wrp_vif.rx <= data[i];
                repeat(clks_per_bit) @(posedge drv_wrp_vif.clk);
            end
            drv_wrp_vif.rx <= 1'b1;
            repeat(clks_per_bit) @(posedge drv_wrp_vif.clk);
        endtask

        // Read one byte from the RX FIFO. The scoreboard checks the data.
        task read_rx();
            @(posedge drv_wrp_vif.clk);
            if(drv_wrp_vif.rx_empty !== 1'b0) begin
                `uvm_error(get_type_name(),"RX FIFO is empty, but a received byte was expected")
                return;
            end
            drv_wrp_vif.rd_uart <= 1'b1;
            @(posedge drv_wrp_vif.clk);
            drv_wrp_vif.rd_uart <= 1'b0;
            @(posedge drv_wrp_vif.clk);
        endtask

        function new(string name = "wrapper_driver", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                drv_wrp_seqitem = wrapper_seqitem::type_id::create("drv_wrp_seqitem"); 
                seq_item_port.get_next_item(drv_wrp_seqitem);   
                 if(!drv_wrp_seqitem.rst_n) drive_reset();

                else drive_frame(drv_wrp_seqitem);

                seq_item_port.item_done();
                `uvm_info(get_type_name(),drv_wrp_seqitem.convert2string_stimulus(),UVM_MEDIUM)
            end
        endtask
   endclass
    
endpackage