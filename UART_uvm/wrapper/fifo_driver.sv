package FIFO_driver_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_seqitem_pkg::*;

    class FIFO_driver extends uvm_driver #(FIFO_seqitem);
        `uvm_component_utils(FIFO_driver)

        virtual fifo_if drv_fifo_vif;
        FIFO_seqitem drv_seqitem;

        function new(string name = "FIFO_driver", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                drv_seqitem = FIFO_seqitem::type_id::create("drv_seqitem");
                seq_item_port.get_next_item(drv_seqitem);
                drv_fifo_vif.rst_n = drv_seqitem.rst_n;
                drv_fifo_vif.wr_en = drv_seqitem.wr_en;
                drv_fifo_vif.rd_en = drv_seqitem.rd_en;
                drv_fifo_vif.data_in = drv_seqitem.data_in;
                @(negedge drv_fifo_vif.clk);
                seq_item_port.item_done();
                `uvm_info("driver--> run_phase",drv_seqitem.convert2string_stimulus(),UVM_HIGH)
            end
        endtask
    endclass
endpackage  