package FIFO_monitor_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_seqitem_pkg::*;

    class FIFO_monitor extends uvm_monitor;
        `uvm_component_utils(FIFO_monitor)

        virtual fifo_if mon_fifo_vif;
        FIFO_seqitem mon_seqitem;
        uvm_analysis_port #(FIFO_seqitem) mon_ap;

        function new(string name = "FIFO_monitor", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            mon_ap = new("mon_ap",this);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                mon_seqitem = FIFO_seqitem::type_id::create("mon_seqitem");
                @(negedge mon_fifo_vif.clk);
                mon_seqitem.rst_n = mon_fifo_vif.rst_n;
                mon_seqitem.wr_en = mon_fifo_vif.wr_en;
                mon_seqitem.rd_en = mon_fifo_vif.rd_en;
                mon_seqitem.data_in = mon_fifo_vif.data_in;
                mon_seqitem.data_out = mon_fifo_vif.data_out;
                mon_seqitem.full = mon_fifo_vif.full;
                mon_seqitem.empty = mon_fifo_vif.empty;
                mon_seqitem.overflow = mon_fifo_vif.overflow;
                mon_seqitem.underflow = mon_fifo_vif.underflow;
                mon_ap.write(mon_seqitem);
                `uvm_info("monitor--> run_phase",mon_seqitem.convert2string(),UVM_HIGH)
            end
        endtask

    endclass

endpackage  