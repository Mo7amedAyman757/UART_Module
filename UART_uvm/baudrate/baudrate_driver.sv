package baudrate_driver_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_seqitem_pkg::*;


    class baudrate_driver extends uvm_driver#(baudrate_seqitem);
        `uvm_component_utils(baudrate_driver)
        
        virtual baudrate_if drv_if;
        baudrate_seqitem drv_seqitem;

        function new(string name = "baudrate_driver",  uvm_component parent = null);
            super.new(name,parent);
        endfunction //new()

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                drv_seqitem = baudrate_seqitem::type_id::create("drv_seqitem");
                seq_item_port.get_next_item(drv_seqitem);
                drv_if.rst_n = drv_seqitem.rst_n;
                drv_if.en = drv_seqitem.en;
                @(negedge drv_if.clk);
                seq_item_port.item_done();
                `uvm_info("run_phase",drv_seqitem.convert2string_stimulus(),UVM_HIGH)
            end
        endtask

    endclass //className extends superClass
    
endpackage