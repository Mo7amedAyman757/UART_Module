module baudrate #(parameter  CLK_FREQ  = 50_000_000, 
                 parameter BAUD_RATE = 9600)
    (
    input  clk,
    input  rst_n,
    input  en,
    output tick
);

    localparam  FINAL_VAL = (CLK_FREQ / (BAUD_RATE * 16)); // number of clk to produce 1 tick 16 is for oversampling
    localparam  CNT_WIDTH = $clog2(FINAL_VAL);

    reg [CNT_WIDTH-1:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n)
            counter <= 13'b0;
        else if(en) begin
            if(counter == FINAL_VAL-1)
                counter <= 'b0; 
            else 
                counter <= counter + 1'b1;
        end
    end

    assign tick = (counter == FINAL_VAL-1);

endmodule