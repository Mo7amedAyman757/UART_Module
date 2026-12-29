package wrapper_coverage_pkg;
import uvm_pkg::*;
import wrapper_seqitem_pkg::*;
`include "uvm_macros.svh"
   
    class wrapper_coverage extends uvm_component;
        `uvm_component_utils(wrapper_coverage)
        
        wrapper_seqitem wrp_cov_seqitem;
        uvm_analysis_export#(wrapper_seqitem) cov_export;
        uvm_tlm_analysis_fifo#(wrapper_seqitem) cov_fifo;

        // covergroup 
        covergroup wrapper_cvg;
            
            cp_w_data: coverpoint wrp_cov_seqitem.w_data {
                bins all_zero   = {8'h00};
                bins all_one    = {8'hFF};
                bins alt_55     = {8'h55};
                bins alt_AA     = {8'hAA};
                bins only_lsb   = {8'h01};
                bins only_msb   = {8'h80};
                bins low_range  = {[8'h02:8'h7F]};
                bins high_range = {[8'h81:8'hFE]};
            }

            
            cp_r_data_ref: coverpoint wrp_cov_seqitem.r_data_ref {
                bins all_zero   = {8'h00};
                bins all_one    = {8'hFF};
                bins alt_55     = {8'h55};
                bins alt_AA     = {8'hAA};
                bins only_lsb   = {8'h01};
                bins only_msb   = {8'h80};
                bins low_range  = {[8'h02:8'h7F]};
                bins high_range = {[8'h81:8'hFE]};
            }

            cross wrp_cov_seqitem.wr_uart, wrp_cov_seqitem.rd_uart;
        endgroup 
        function new(string name = "wrapper_coverage", uvm_component parent = null);
            super.new(name,parent);
            wrapper_cvg = new();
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
                cov_fifo.get(wrp_cov_seqitem);    
                wrapper_cvg.sample();
            end
        endtask

    endclass
endpackage