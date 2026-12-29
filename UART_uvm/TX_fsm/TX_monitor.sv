package TX_monitor_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"  
import TX_seqitem_pkg::*;

    class TX_monitor extends uvm_monitor;
        `uvm_component_utils(TX_monitor)

        TX_seqitem mon_seqitem;
        virtual TX_if mon_txif;
        uvm_analysis_port #(TX_seqitem) mon_ap;
        
        function new(string name = "TX_monitor", uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            mon_ap = new("mon_ap", this);
        endfunction
        
        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                mon_seqitem = TX_seqitem::type_id::create("mon_seqitem");
                @(negedge mon_txif.clk);
                mon_seqitem.rst_n = mon_txif.rst_n;
                mon_seqitem.s_tick = mon_txif.s_tick;
                mon_seqitem.tx_din = mon_txif.tx_din;
                mon_seqitem.tx_start = mon_txif.tx_start;
                mon_seqitem.tx_done_tick = mon_txif.tx_done_tick;
                mon_seqitem.tx_rd = mon_txif.tx_rd;
                mon_seqitem.tx = mon_txif.tx;
                mon_ap.write(mon_seqitem);
                `uvm_info(get_type_name(),mon_seqitem.convert2string_stimulus(),UVM_MEDIUM)
            end
        endtask
        
    endclass //className extends superClass

endpackage