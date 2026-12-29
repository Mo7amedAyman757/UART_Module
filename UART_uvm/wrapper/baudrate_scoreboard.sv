package baudrate_scoreboard_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import baudrate_seqitem_pkg::*;

    class baudrate_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(baudrate_scoreboard)

        baudrate_seqitem sb_seqitem;
        uvm_analysis_port #(baudrate_seqitem) sb_export;
        uvm_tlm_analysis_fifo #(baudrate_seqitem) sb_fifo;

        int correct_count, error_count;

        int FINAL_VAL = 13'd324; // 50M/9600 * 16
        logic [13:0] ref_counter;

        function new(string name = "baudrate_scoreboard", uvm_component parent = null);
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
                sb_fifo.get(sb_seqitem);
                ref_model(sb_seqitem);
                if(sb_seqitem.tick !== sb_seqitem.tick) begin
                    `uvm_error("SCOREBOARD", $sformatf("Tick mismatch: DUT tick = %0b, Reference tick = %0b", sb_seqitem.tick, sb_seqitem.tick))
                    error_count++;
                end else begin
                    correct_count++;
                end
            end
        endtask
        
        task ref_model(baudrate_seqitem baudrateseqitem);
            if(!baudrateseqitem.rst_n)
                ref_counter <= 13'b0;
            else if(baudrateseqitem.en) begin
                if(ref_counter == FINAL_VAL)
                    ref_counter <= 'b0; 
                else 
                    ref_counter <= ref_counter + 1'b1;
            end
            baudrateseqitem.tick = (ref_counter == FINAL_VAL);
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("Baudrate_SCOREBOARD", $sformatf("Correct Count: %0d, Error Count: %0d", correct_count, error_count), UVM_LOW)
        endfunction

    endclass
    
endpackage