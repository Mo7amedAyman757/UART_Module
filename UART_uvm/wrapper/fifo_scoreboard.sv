package FIFO_scoreboard_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import FIFO_seqitem_pkg::*;

    class FIFO_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(FIFO_scoreboard)

        FIFO_seqitem sb_seq_item;
        uvm_analysis_export #(FIFO_seqitem) sb_export;
        uvm_tlm_analysis_fifo #(FIFO_seqitem) sb_fifo;

        int error_count, correct_count;
        
        logic [7:0] fifo_mem [7:0];
        logic [8:0] count;

        logic [2:0] wr_ptr, rd_ptr;

        logic [7:0] dataout_ref;
        logic full_ref;
        logic empty_ref;
        logic overflow_ref;
        logic underflow_ref;

        function new(string name = "FIFO_scoreboard", uvm_component parent = null);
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
                sb_fifo.get(sb_seq_item);
                // In the wrapper the inputs change after posedge, so a negedge sample holds
                // the inputs of the NEXT posedge and the outputs of the PREVIOUS one:
                // compare first, then update the model. Reset is asynchronous, so it is applied first.
                if(sb_seq_item.rst_n === 1'b0)
                    ref_model(sb_seq_item);
                if((sb_seq_item.data_out !== dataout_ref) || (sb_seq_item.full !== full_ref) ||
                 (sb_seq_item.empty !== empty_ref) || (sb_seq_item.overflow !== overflow_ref) || 
                 (sb_seq_item.underflow !== underflow_ref)) begin
                    `uvm_error("Scoreboard--> run_phase","Mismatch between DUT and reference model")
                    error_count++;
                end else begin
                    correct_count++;
                end
                if(sb_seq_item.rst_n !== 1'b0)
                    ref_model(sb_seq_item);
            end
        endtask

        task ref_model(FIFO_seqitem seq_item);

            if(!seq_item.rst_n) begin
                dataout_ref = 8'd0;
                full_ref = 1'd0;
                empty_ref = 1'd1;
                overflow_ref = 1'd0;
                underflow_ref = 1'd0;
                wr_ptr = 3'd0;
                rd_ptr = 3'd0;
                count = 3'd0;
            end else begin
                if(seq_item.wr_en && count < 8) begin
                    fifo_mem [wr_ptr] = seq_item.data_in;
                    wr_ptr = wr_ptr + 1'b1;   
                end else begin
                    if(seq_item.wr_en & full_ref) begin
                        overflow_ref = 1'b1;    
                    end else begin
                        overflow_ref = 1'b0;
                    end
                end

                if(seq_item.rd_en && count != 0) begin
                    dataout_ref = fifo_mem [rd_ptr];
                    rd_ptr = rd_ptr + 1'b1;   
                end else begin
                    if(seq_item.rd_en & empty_ref) begin
                        underflow_ref = 1'b1;    
                    end else begin
                        underflow_ref = 1'b0;
                    end
                end

                if(({seq_item.wr_en, seq_item.rd_en} == 2'b10) && !full_ref)
                    count = count + 1'b1;
                else if (({seq_item.wr_en, seq_item.rd_en} == 2'b01) && !empty_ref)
                    count = count - 1'b1;
                else if ({seq_item.wr_en, seq_item.rd_en} == 2'b11) begin
                    if(full_ref)
                        count = count - 1'b1;
                    else if(empty_ref)
                        count = count + 1'b1;
                    else 
                        count = count;   
                end
            end
                        
            full_ref = (count == 8'd8);
            empty_ref = (count == 8'd0);

        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);;
            `uvm_info("Fifo_Scoreboard--> report_phase", $sformatf("Total correct transactions = %0d", correct_count), UVM_LOW)
            `uvm_info("Fifo_Scoreboard--> report_phase", $sformatf("Total error transactions = %0d", error_count), UVM_LOW)
        endfunction
    endclass

endpackage