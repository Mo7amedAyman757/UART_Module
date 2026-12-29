package baudrate_monitor_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_seqitem_pkg::*;

    class baudrate_monitor extends uvm_monitor;
        `uvm_component_utils(baudrate_monitor)
        
        virtual baudrate_if mon_if;
        baudrate_seqitem mon_seqitem;
        uvm_analysis_port#(baudrate_seqitem) mon_ap;

        function new(string name = "baudrate_monitor",  uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            mon_ap = new("mon_ap",this);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                mon_seqitem = baudrate_seqitem::type_id::create("mon_seqitem");
                @(negedge mon_if.clk);
                mon_seqitem.rst_n = mon_if.rst_n;
                mon_seqitem.en = mon_if.en;
                mon_ap.write(mon_seqitem);
                `uvm_info("run_phase",mon_seqitem.convert2string_stimulus(),UVM_HIGH)
            end
        endtask

    endclass //className extends superClass
    
endpackage