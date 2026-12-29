package RX_driver_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_seqitem_pkg::*;

    class RX_driver extends uvm_driver#(RX_seqitem);
    `uvm_component_utils(RX_driver)

    virtual RX_if drv_rxvif;
    RX_seqitem drv_seqitem;
    //uvm_analysis_port #(RX_seqitem) drv_ap;

    int unsigned ticks_per_bit = 16;

    task wait_ticks(int unsigned n);
        repeat(n) @(posedge drv_rxvif.clk iff drv_rxvif.s_tick);
    endtask

    task drive_reset();
        drv_rxvif.rst_n <= 1'b0;
        drv_rxvif.rx    <= 1'b1;
        repeat (5) @(posedge drv_rxvif.clk);
        drv_rxvif.rst_n <= 1'b1;
        repeat (2) @(posedge drv_rxvif.clk);
    endtask

    task drive_frame(bit [7:0] data, int unsigned idle_bit);
        drv_rxvif.rx <= 1'b0;
        wait_ticks(ticks_per_bit);
        for(int i = 0; i < 8; i++) begin
            drv_rxvif.rx <= data[i];
            wait_ticks(ticks_per_bit);
        end
        // stop bit, then the requested number of idle bits
        drv_rxvif.rx <= 1'b1;
        wait_ticks(ticks_per_bit * (1 + idle_bit));
    endtask

    function new(string name = "RX_driver",uvm_component parent = null);
        super.new(name,parent); 
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        //drv_ap = new("drv_ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        super.run_phase(phase);

        drv_rxvif.rst_n <= 1'b1;
        drv_rxvif.rx <= 1'b1;
        
        forever begin
            seq_item_port.get_next_item(drv_seqitem);  
            if(!drv_seqitem.rst_n) drive_reset();

            else begin
                drive_frame(drv_seqitem.data, drv_seqitem.idle_bits);
            end

            seq_item_port.item_done();
            `uvm_info(get_type_name(),drv_seqitem.convert2string_stimulus(),UVM_MEDIUM)
        end
    endtask //run_phase

    endclass : RX_driver

endpackage