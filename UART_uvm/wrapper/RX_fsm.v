module RX_fsm #(parameter DBITS = 8, SB_TICK = 16)(
    input clk, rst_n,
    input rx,
    input s_tick,
    output [DBITS-1:0] rx_dout,
    output reg rx_done_tick
);

    localparam IDLE = 0, START = 1,
                DATA = 2, STOP = 3;

    reg [1:0] state_next, state_reg;
    reg [3:0] s_next, s_reg;
    reg [DBITS-1:0] b_reg, b_next;
    reg [2:0] nbit_reg, nbit_next;

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            state_reg <= IDLE;
            s_reg <= 0;
            b_reg <= 0;
            nbit_reg <= 0;   
        end
        else begin
            state_reg <= state_next;
            s_reg <= s_next;
            b_reg <= b_next;
            nbit_reg <= nbit_next;   
        end
    end

    always @(*) begin
        state_next = state_reg;
        s_next = s_reg;
        b_next = b_reg;
        nbit_next = nbit_reg;  
        rx_done_tick = 1'b0;

        case (state_reg) 
            IDLE: begin
                if(!rx) begin
                    s_next = 0;
                    state_next = START;
                end    
            end

            START: begin
                if(s_tick) begin
                    if(s_reg == 7) begin
                        s_next = 0; 
                        nbit_next = 0;
                        state_next = DATA;   
                    end 
                    else
                        s_next = s_reg + 1'b1;     
                end        
            end

            DATA: begin
                if(s_tick) begin
                    if(s_reg == 15) begin
                        s_next = 0; 
                        b_next = {rx, b_reg[DBITS-1:1]};
                        if(nbit_reg == (DBITS-1)) 
                            state_next = STOP;    
                        else
                            nbit_next = nbit_reg + 1'b1;     
                    end 
                    else
                        s_next = s_reg + 1'b1;     
                end                
            end

            STOP: begin
                if(s_tick) begin
                    if(s_reg == SB_TICK-1) begin
                        state_next = IDLE;  
                        rx_done_tick = 1'b1; 
                    end 
                    else
                        s_next = s_reg + 1'b1;
                end    
            end

            default: state_next = IDLE;
        endcase
    end

    assign rx_dout = b_reg;

`ifdef SIM

`endif

endmodule