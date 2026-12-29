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