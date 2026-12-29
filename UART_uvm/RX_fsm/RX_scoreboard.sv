package RX_scoreboard_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import RX_seqitem_pkg::*;

    class RX_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(RX_scoreboard)

        RX_seqitem sent_item;

        uvm_tlm_analysis_fifo #(RX_seqitem) sb_fifo;
        uvm_analysis_export #(RX_seqitem) sb_export;
        
        int error_count, correct_count;   // counted per clock
        int frame_count;                  // frames completed by the ref model
        
        // reference model outputs
        typedef enum {IDLE, START, DATA, STOP} state_e;

        state_e state_reg;
        int unsigned nbit_reg;
        int unsigned s_reg;
        bit [7:0] b_reg;

        bit [7:0] rx_dout_ref;
        bit       rx_done_tick_ref;
        

        function new(string name = "RX_scoreboard",uvm_component parent = null);
            super.new(name,parent); 
            error_count   = 0;
            correct_count = 0;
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
                sb_fifo.get(sent_item);     // one clock sample
                ref_model(sent_item);
                compare(sent_item);
            end
        endtask

        function void reset_model();
            state_reg = IDLE;
            s_reg = 0;
            nbit_reg = 0;
            b_reg = 0;
            rx_done_tick_ref = 0;
            rx_dout_ref = 0;
        endfunction

        // Called once per clock with the values sampled at that clock edge
        task ref_model(RX_seqitem sent);
            if(!sent.rst_n) begin
                reset_model();
                return;
            end    

            // outputs seen at this edge come from the state before the edge
            rx_dout_ref      = b_reg;
            rx_done_tick_ref = (state_reg == STOP) && sent.s_tick && (s_reg == 15);
        
            // state update caused by this edge
            case(state_reg) 
                IDLE: begin
                    if(!sent.rx) begin
                        s_reg = 0;  
                        state_reg = START;      
                    end    
                end

                START: begin
                    if(sent.s_tick) begin
                        if(s_reg == 7) begin
                            state_reg = DATA;  
                            s_reg = 0;
                            nbit_reg = 0;        
                        end    
                        else
                            s_reg++;    
                    end
                end

                DATA: begin
                    if(sent.s_tick) begin
                        if(s_reg == 15) begin
                            b_reg = {sent.rx, b_reg[7:1]};    
                            s_reg = 0;
                            if(nbit_reg == 7)
                                state_reg = STOP;  
                            else
                                nbit_reg++;    
                        end    
                        else 
                            s_reg++;
                    end
                end

                STOP: begin
                    if(sent.s_tick) begin
                        if(s_reg == 15) begin
                            state_reg = IDLE;
                            frame_count++;
                        end
                        else 
                            s_reg++;    
                    end  
                end
            endcase 
        endtask

        task compare(RX_seqitem act);
            if(act.rx_done_tick !== rx_done_tick_ref) begin
                `uvm_error(get_type_name(),$sformatf("RX_done_tick mismatch: DUT=%0b, REF=%0b",
                                                     act.rx_done_tick, rx_done_tick_ref))
                error_count++;
            end
            if(act.rx_dout !== rx_dout_ref) begin
                `uvm_error(get_type_name(),$sformatf("RX_dout mismatch: DUT=0x%02h, REF=0x%02h",
                                                     act.rx_dout, rx_dout_ref))
                error_count++;
            end
            if(act.rx_done_tick === rx_done_tick_ref && act.rx_dout === rx_dout_ref)
                correct_count++;
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("RX_SB", $sformatf("Frames = %0d, Correct Count = %0d, Error Count = %0d",
                                         frame_count, correct_count, error_count), UVM_LOW)
            if(frame_count == 0)
                `uvm_error("RX_SB", "No frames were checked")
        endfunction
    endclass

endpackage