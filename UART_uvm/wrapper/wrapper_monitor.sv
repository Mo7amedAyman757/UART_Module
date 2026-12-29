package wrapper_monitor_pkg;
import uvm_pkg::*;
import wrapper_seqitem_pkg::*;
import wrapper_seqitem_pkg::*;
`include "uvm_macros.svh"
   
   class wrapper_monitor extends uvm_monitor;
        `uvm_component_utils(wrapper_monitor)
        
        virtual wrapper_if mon_wrp_vif;
        wrapper_seqitem mon_wrp_seqitem;
        uvm_analysis_port#(wrapper_seqitem) mon_ap;

        function new(string name = "wrapper_monitor", uvm_component parent = null);
            super.new(name,parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            mon_ap = new("mon_ap", this);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                mon_wrp_seqitem = wrapper_seqitem::type_id::create("mon_wrp_seqitem");  
                @(negedge mon_wrp_vif.clk);
                mon_wrp_seqitem.rst_n = mon_wrp_vif.rst_n;
                // baudrate signals
                mon_wrp_seqitem.baud_en = mon_wrp_vif.baud_en;
                // tx & tx_fifo

                mon_wrp_seqitem.wr_uart = mon_wrp_vif.wr_uart;
                mon_wrp_seqitem.w_data = mon_wrp_vif.w_data;
                mon_wrp_seqitem.tx_ref = mon_wrp_vif.tx;
                mon_wrp_seqitem.tx_full_ref = mon_wrp_vif.tx_full;
                mon_wrp_seqitem.tx_underflow_ref = mon_wrp_vif.tx_underflow;
                mon_wrp_seqitem.tx_overflow_ref = mon_wrp_vif.tx_overflow;

                // rx & rx_fifo
                mon_wrp_seqitem.rx = mon_wrp_vif.rx;
                mon_wrp_seqitem.rd_uart = mon_wrp_vif.rd_uart;
                mon_wrp_seqitem.r_data_ref = mon_wrp_vif.r_data;
                mon_wrp_seqitem.rx_empty_ref = mon_wrp_vif.rx_empty;
                mon_wrp_seqitem.rx_full_ref = mon_wrp_vif.rx_full;
                mon_wrp_seqitem.rx_underflow_ref = mon_wrp_vif.rx_underflow;
                mon_wrp_seqitem.rx_overflow_ref = mon_wrp_vif.rx_overflow;
               
                mon_ap.write(mon_wrp_seqitem);
                `uvm_info(get_type_name(),mon_wrp_seqitem.convert2string(),UVM_HIGH) // every clock  
            end
        endtask
   endclass
    
endpackage