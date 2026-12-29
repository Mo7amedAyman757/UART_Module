package baudrate_coverage_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_seqitem_pkg::*;

    class baudrate_coverage extends uvm_component;
        `uvm_component_utils(baudrate_coverage)

        baudrate_seqitem cov_seqitem;
        uvm_analysis_port #(baudrate_seqitem) cov_export;
        uvm_tlm_analysis_fifo #(baudrate_seqitem) cov_fifo;

        // covergroup
        covergroup BRate_cvg;
            rst_cvg: coverpoint cov_seqitem.rst_n;

            en_cvg: coverpoint cov_seqitem.rst_n;
        endgroup
        function new(string name = "baudrate_coverage", uvm_component parent = null);
            super.new(name,parent);
            BRate_cvg = new();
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
                BRate_cvg.sample();
            end
        endtask
    endclass
    
endpackage