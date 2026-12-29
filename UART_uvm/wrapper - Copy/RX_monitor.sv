package RX_monitor_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_seqitem_pkg::*;

    class RX_monitor extends uvm_monitor;
        `uvm_component_utils(RX_monitor)

        virtual RX_if mon_rxvif;
        RX_seqitem mon_seqitem;
        uvm_analysis_port #(RX_seqitem) mon_ap;

        function new(string name = "RX_monitor",uvm_component parent = null);
            super.new(name,parent); 
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            mon_ap = new("mon_ap",this);
        endfunction

        // One item per clock: the scoreboard ref_model is a clock-by-clock FSM
        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            
            forever begin
                @(posedge mon_rxvif.clk);
                mon_seqitem = RX_seqitem::type_id::create("mon_seqitem");
                mon_seqitem.rst_n        = mon_rxvif.rst_n;
                mon_seqitem.rx           = mon_rxvif.rx;
                mon_seqitem.s_tick       = mon_rxvif.s_tick;
                mon_seqitem.rx_dout      = mon_rxvif.rx_dout;
                mon_seqitem.rx_done_tick = mon_rxvif.rx_done_tick;
                mon_ap.write(mon_seqitem);

                if(mon_seqitem.rx_done_tick === 1'b1)
                    `uvm_info(get_type_name(),mon_seqitem.convert2string(),UVM_MEDIUM)
            end
        endtask //run_phase

    endclass : RX_monitor 

endpackage