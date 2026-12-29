package TX_scoreboard_pkg;
import uvm_pkg::*;
`include "uvm_macros.svh"
import TX_seqitem_pkg::*;

    // Expects one snapshot per rising edge (sampled at posedge clk):
    // inputs = values the DUT samples at this edge, outputs = values from before this edge.
    class TX_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(TX_scoreboard)

        TX_seqitem sb_seqitem;
        uvm_analysis_export   #(TX_seqitem) sb_export;
        uvm_tlm_analysis_fifo #(TX_seqitem) sb_fifo;

        localparam int SB_TICK = 16;

        typedef enum {IDLE, START, DATA, STOP} state_e;
        state_e      state_reg;
        int unsigned nbit_reg;
        int unsigned s_reg;
        bit [7:0]    b_reg;

        bit tx_donetick_ref;      // expected tx_done_tick at this edge
        bit tx_rd_ref;      // expected tx_rd at this edge
        bit tx_ref;               // expected tx at this edge
        bit tx_next_ref;          // level tx takes after this edge (tx is registered)

        // model position before the update, for error messages
        state_e      state_dbg;
        int unsigned s_dbg, nbit_dbg;

        bit [7:0] queue_data_in[$];  // bytes accepted by the DUT
        bit [7:0] queue_data_out[$];  // bytes accepted by the DUT
        bit [7:0] tx_shift;  // bytes sent by the DUT
        int error_count, correct_count;

        function new(string name = "TX_scoreboard", uvm_component parent = null);
            super.new(name, parent);
            reset_model();
            error_count   = 0;
            correct_count = 0;
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            sb_export = new("sb_export", this);
            sb_fifo   = new("sb_fifo", this);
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
                compare(sb_seqitem);
            end
        endtask

        function void reset_model();
            state_reg       = IDLE;
            nbit_reg        = 0;
            s_reg           = 0;
            b_reg           = 0;
            tx_ref          = 1'b1;
            tx_next_ref     = 1'b1;
            tx_donetick_ref = 1'b0;
            tx_rd_ref = 1'b0;
        endfunction

        task ref_model(TX_seqitem item);
            if (!item.rst_n) begin
                reset_model();
                state_dbg = IDLE;
                s_dbg     = 0;
                nbit_dbg  = 0;
                return;
            end

            state_dbg = state_reg;
            s_dbg     = s_reg;
            nbit_dbg  = nbit_reg;

            // tx is a register: at this edge it shows the level computed in the previous cycle
            tx_ref          = tx_next_ref;
            tx_donetick_ref = 1'b0;
            tx_rd_ref = 1'b0;

            case (state_reg)
                IDLE: begin
                    tx_next_ref = 1'b1;
                    if (item.tx_start) begin
                        state_reg = START;
                        s_reg     = 0;
                        tx_rd_ref = 1'b1;
                        // b_reg     = item.tx_din;
                    end
                end
                START: begin
                    tx_next_ref = 1'b0;
                    b_reg     = item.tx_din;
                    if (item.s_tick) begin
                        if (s_reg == 15) begin
                            s_reg     = 0;
                            nbit_reg  = 0;
                            state_reg = DATA;
                            queue_data_in.push_back(item.tx_din);
                        end
                        else
                            s_reg++;
                    end
                end
                DATA: begin
                    tx_next_ref = b_reg[0];
                    if (item.s_tick) begin
                        if(s_reg == 7) 
                            tx_shift = {item.tx, tx_shift[7:1]};
                            
                        if (s_reg == 15) begin
                            s_reg = 0;
                            b_reg = {1'b0, b_reg[7:1]};
                            if (nbit_reg == 7) begin
                                state_reg = STOP;
                                queue_data_out.push_back(tx_shift);
                            end
                            else
                                nbit_reg++;
                        end
                        else
                            s_reg++;
                    end
                end
                STOP: begin
                    tx_next_ref = 1'b1;
                    if (item.s_tick) begin
                        if (s_reg == SB_TICK-1) begin
                            tx_donetick_ref = 1'b1;
                            state_reg       = IDLE;
                        end
                        else
                            s_reg++;
                    end
                end
            endcase
        endtask

        task compare(TX_seqitem item);
            if (tx_donetick_ref !== item.tx_done_tick || tx_ref !== item.tx || tx_rd_ref !== item.tx_rd) begin
                `uvm_error("TX_SB", $sformatf(
                    "tx: exp=%0b act=%0b | tx_done_tick: exp=%0b act=%0b | tx_rd: exp=%0b act=%0b | model %s, s_reg=%0d, nbit=%0d",
                    tx_ref, item.tx, tx_donetick_ref, item.tx_done_tick, tx_rd_ref, item.tx_rd,
                    state_dbg.name(), s_dbg, nbit_dbg))
                error_count++;
            end
            else
                correct_count++;
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("TX_Scoreboard", $sformatf("Bytes received: %p", queue_data_in), UVM_LOW)
            `uvm_info("TX_Scoreboard", $sformatf("Bytes sent: %p", queue_data_out), UVM_LOW)
            `uvm_info("TX_Scoreboard", $sformatf("Correct Count = %0d, Error Count = %0d",
                                         correct_count, error_count), UVM_LOW)
        endfunction

    endclass

endpackage