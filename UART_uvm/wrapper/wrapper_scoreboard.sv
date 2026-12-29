package wrapper_scoreboard_pkg;
import uvm_pkg::*;
import wrapper_seqitem_pkg::*;
import wrapper_config_pkg::*;
`include "uvm_macros.svh"
   

    class wrapper_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(wrapper_scoreboard)
        
        wrapper_seqitem wrp_sb_seqitem;
        uvm_analysis_export#(wrapper_seqitem) sb_export;
        uvm_tlm_analysis_fifo#(wrapper_seqitem) sb_fifo;

        function new(string name = "wrapper_scoreboard", uvm_component parent = null);
            super.new(name,parent);
            
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sb_export = new("sb_export",this);
            sb_fifo = new("sb_fifo",this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            sb_export.connect(sb_fifo.analysis_export);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                sb_fifo.get(wrp_sb_seqitem);    
            end
        endtask
    endclass
endpackage