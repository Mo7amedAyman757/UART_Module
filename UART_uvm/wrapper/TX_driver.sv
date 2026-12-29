package TX_driver_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"  
import TX_seqitem_pkg::*;

    class TX_driver extends uvm_driver#(TX_seqitem);
        `uvm_component_utils(TX_driver)

        TX_seqitem drv_seqitem;
        virtual TX_if drv_txif;

        int unsigned ticks_per_bit = 16;

        task wait_tick(int unsigned n);
            repeat(n) @(posedge drv_txif.clk iff drv_txif.s_tick); 
        endtask 

        task gen_ticks(int unsigned n);
            repeat(n-1) @(posedge drv_txif.clk);
            drv_txif.s_tick <= 1'b1;
            @(posedge drv_txif.clk);
            drv_txif.s_tick <= 1'b0;
        endtask

        task drive_reset();
            drv_txif.rst_n <= 1'b0;
            drv_txif.tx_start <= 1'b0;
            drv_txif.s_tick <= 1'b0;
            repeat (5) @(posedge drv_txif.clk);
            drv_txif.rst_n <= 1'b1;
            repeat (2) @(posedge drv_txif.clk);
        endtask

        task drive_frame(bit [7:0] data);
            event start_done;  

            fork 
                begin : start_proc
                    `uvm_info(get_type_name(),$sformatf("Thread 1 started"),UVM_MEDIUM)
                    @(posedge drv_txif.clk);
                    drv_txif.tx_start <= 1'b1;
                    drv_txif.tx_din <= data;
                    @(posedge drv_txif.clk); 
                    drv_txif.tx_start <= 1'b0;  
                    -> start_done;  
                    `uvm_info(get_type_name(),$sformatf("Thread 1 finished"),UVM_MEDIUM)
                end

                begin : tick_proc 
                    wait(start_done.triggered);
                    `uvm_info(get_type_name(),$sformatf("Thread 2 started"),UVM_MEDIUM)
                    fork
                        repeat(160) gen_ticks(ticks_per_bit);
                    join_none
                    @(posedge drv_txif.clk iff drv_txif.tx_done_tick);  // frame finished
                    disable fork;                         // stop gen_ticks
                    `uvm_info(get_type_name(), "Thread 2 finished", UVM_MEDIUM)
                end
            join
            drv_txif.s_tick <= 1'b0;
        endtask

        function new(string name = "TX_driver", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        task run_phase(uvm_phase phase);
            super.connect_phase(phase);
            forever begin
                drv_seqitem = TX_seqitem::type_id::create("drv_seqitem");
                seq_item_port.get_next_item(drv_seqitem);
                 if(!drv_seqitem.rst_n) drive_reset();

                else begin
                    drive_frame(drv_seqitem.tx_din);
                end
                seq_item_port.item_done();
                `uvm_info(get_type_name(),drv_seqitem.convert2string_stimulus(),UVM_MEDIUM)
            end
        endtask

    endclass //className extends superClass

endpackage