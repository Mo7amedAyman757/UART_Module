module baudrate #(parameter  CLK_FREQ  = 50_000_000, 
                 parameter BAUD_RATE = 9600)
    (
    input  clk,
    input  rst_n,
    input  en,
    output tick
);

    localparam FINAL_VAL = (CLK_FREQ / (BAUD_RATE * 16)); // number of clk to produce 1 tick 16 is for oversampling
    localparam CNT_WIDTH = $clog2(FINAL_VAL);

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

`ifdef SIM

    property reset_baudrate;
        @(posedge clk)
        (!rst_n) |=> (tick == 1'b0 && counter == 0);
    endproperty

    property tick_baudrate;
        @(posedge clk) disable iff (!rst_n)
        (counter == FINAL_VAL-1)|=> (tick == 1'b1);
    endproperty
`endif
endmodule