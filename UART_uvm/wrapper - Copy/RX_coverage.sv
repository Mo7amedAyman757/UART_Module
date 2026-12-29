package RX_coverage_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_seqitem_pkg::*;

    class RX_coverage extends uvm_component;
        `uvm_component_utils(RX_coverage)

        RX_seqitem cov_seqitem;
        uvm_tlm_analysis_fifo #(RX_seqitem) cov_fifo;
        uvm_analysis_export #(RX_seqitem) cov_export;

        // covergroup 
        covergroup RX_cov;

            cp_data: coverpoint cov_seqitem.rx_dout {
                bins all_zero   = {8'h00};
                bins all_one    = {8'hFF};
                bins alt_55     = {8'h55};
                bins alt_AA     = {8'hAA};
                bins only_lsb   = {8'h01};
                bins only_msb   = {8'h80};
                bins low_range  = {[8'h02:8'h7F]};
                bins high_range = {[8'h81:8'hFE]};
            }

            cp_lsb:  coverpoint cov_seqitem.rx_dout[0];
            cp_msb:  coverpoint cov_seqitem.rx_dout[7];

            cp_done: coverpoint cov_seqitem.rx_done_tick { bins seen = {1}; }


        endgroup

        function new(string name = "RX_coverage",uvm_component parent = null);
            super.new(name,parent); 
            RX_cov = new();
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            cov_export = new("cov_export",this);
            cov_fifo = new("cov_fifo",this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            cov_export.connect(cov_fifo.analysis_export);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                cov_fifo.get(cov_seqitem);
                // items arrive every clock; rx_dout is only valid on rx_done_tick
                if(cov_seqitem.rx_done_tick === 1'b1)
                    RX_cov.sample();
            end
        endtask
    endclass


endpackage