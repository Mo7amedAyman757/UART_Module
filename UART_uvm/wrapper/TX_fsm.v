module TX_fsm #(parameter DBITS = 8, SB_TICK = 16)(
    input clk,
    input rst_n,
    input s_tick,
    input [DBITS-1:0] tx_din,
    input tx_start,
    output reg tx_done_tick,
    output reg tx_rd,
    output tx
);
    
    localparam IDLE = 0, START = 1,
               DATA = 2, STOP = 3;

    reg [1:0] state_reg, state_next;
    reg [3:0] s_reg, s_next;
    reg [2:0] nbits_reg, nbits_next;
    reg [7:0] b_reg, b_next;
    reg tx_reg, tx_next;

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state_reg <= IDLE;
            s_reg <= 0;
            nbits_reg <= 0;
            b_reg <= 0;
            tx_reg <= 1'b1;
        end 
        else begin
            state_reg <= state_next;
            s_reg <= s_next;
            nbits_reg <= nbits_next;
            b_reg <= b_next;
            tx_reg <= tx_next;
        end
    end

    always @(*) begin
        state_next = state_reg;
        s_next = s_reg;
        nbits_next = nbits_reg;
        b_next = b_reg;
        tx_next = tx_reg;
        tx_done_tick = 1'b0;
        tx_rd = 1'b0;

        case(state_reg)
            IDLE: begin
                tx_next = 1'b1;
                if(tx_start) begin
                    s_next = 0; 
                    tx_rd = 1'b1;
                    // b_next = tx_din;   
                    state_next = START;
                end
            end
            START: begin
                tx_next = 1'b0;
                b_next = tx_din;   
                if(s_tick) begin
                    if(s_reg == 15) begin
                        s_next = 0;
                        nbits_next = 0;
                        state_next = DATA;    
                    end 
                    else begin
                        s_next = s_reg + 1'b1;    
                    end
                end
            end
            DATA: begin
                tx_next = b_reg[0];
                if(s_tick) begin
                    if(s_reg == 15) begin
                        s_next = 0;
                        b_next = {1'b0,b_reg[DBITS-1:1]};
                        if(nbits_reg == (DBITS-1))
                            state_next = STOP;
                        else
                            nbits_next = nbits_reg + 1'b1;         
                    end 
                    else
                        s_next = s_reg + 1'b1;
                end
            end
            STOP: begin
                tx_next = 1'b1;   
                if(s_tick) begin 
                    if(s_reg == (SB_TICK-1)) begin
                        tx_done_tick = 1'b1;
                        state_next = IDLE;    
                    end
                    else 
                        s_next = s_reg + 1'b1;    
                end
            end
            default: state_next = IDLE;   
        endcase
    end

    assign tx = tx_reg;

`ifdef SIM

`endif

endmodule