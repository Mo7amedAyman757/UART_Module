package FIFO_coverage_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_seqitem_pkg::*;

    class FIFO_coverage extends uvm_component;
        `uvm_component_utils(FIFO_coverage)
        
        FIFO_seqitem cv_seq_item;
        uvm_analysis_export #(FIFO_seqitem) cov_export;
        uvm_tlm_analysis_fifo #(FIFO_seqitem) cov_fifo;

        // covergroup
        covergroup fifo_cvg;
            wr_cvg: coverpoint cv_seq_item.wr_en;
            rd_cvg: coverpoint cv_seq_item.rd_en;
            overflow_cvg : coverpoint cv_seq_item.overflow;
            full_cvg : coverpoint cv_seq_item.full;
            empty_cvg : coverpoint cv_seq_item.empty;
            underflow_cvg : coverpoint cv_seq_item.underflow;  

            overflow_C: cross wr_cvg, rd_cvg , overflow_cvg;
            full_C: cross wr_cvg, rd_cvg , full_cvg;
            empty_C: cross wr_cvg, rd_cvg , empty_cvg;
            underflow_C: cross wr_cvg, rd_cvg , underflow_cvg;
        endgroup

        function new(string name = "FIFO_coverage", uvm_component parent = null);
            super.new(name,parent);
            fifo_cvg = new();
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
                cov_fifo.get(cv_seq_item);
                fifo_cvg.sample();
            end
        endtask
    endclass

endpackage