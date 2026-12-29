package TX_coverage_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import TX_seqitem_pkg::*;

    class TX_coverage extends uvm_component;
        `uvm_component_utils(TX_coverage)

        TX_seqitem cov_seqitem;
        uvm_analysis_export #(TX_seqitem) cov_export;
        uvm_tlm_analysis_fifo #(TX_seqitem) cov_fifo;

        // covergroup 
        covergroup TX_cvg;

            cp_data: coverpoint cov_seqitem.tx_din {
                bins all_zero   = {8'h00};
                bins all_one    = {8'hFF};
                bins alt_55     = {8'h55};
                bins alt_AA     = {8'hAA};
                bins only_lsb   = {8'h01};
                bins only_msb   = {8'h80};
                bins low_range  = {[8'h02:8'h7F]};
                bins high_range = {[8'h81:8'hFE]};
            }

            cp_tx_start:  coverpoint cov_seqitem.tx_start;
            cp_tx:  coverpoint cov_seqitem.tx;
            
            cp_done: coverpoint cov_seqitem.tx_done_tick { bins seen = {1}; }
                
        endgroup

        function new(string name = "TX_coverage", uvm_component parent = null);
            super.new(name,parent);
            TX_cvg = new();
        endfunction //new()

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
                TX_cvg.sample();
            end
        endtask

    endclass //className extends superClass

endpackage