module fifo
    #(parameter FIFO_WIDTH = 8, parameter FIFO_DEPTH = 8)(
    input clk, 
    input rst_n,
    input wr_en, 
    input rd_en,
    input [FIFO_WIDTH-1:0] data_in,
    output full,
    output empty,
    output reg overflow, 
    output reg underflow,
    output reg [FIFO_WIDTH-1:0] data_out
);
    
    localparam max_fifo_addr = $clog2(FIFO_DEPTH);

    reg [max_fifo_addr-1:0] rd_ptr, wr_ptr;
    
    reg [max_fifo_addr:0] count;
    
    reg [FIFO_WIDTH-1:0] fifo_mem [FIFO_DEPTH-1:0];

    // write
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            wr_ptr <= 3'd0;
            overflow <= 1'b0;
        end else if(wr_en && count < FIFO_DEPTH) begin
                fifo_mem[wr_ptr] <= data_in;
                wr_ptr <= wr_ptr + 1'b1;
        end else begin
            if(wr_en & full)
                overflow <= 1'b1;
            else 
                overflow <= 1'b0;
        end
    end

    // read
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            rd_ptr <= 3'd0;
            data_out <= 8'd0;
            underflow <= 1'b0;
        end else if(rd_en && count != 0) begin
            data_out <= fifo_mem[rd_ptr];
            rd_ptr <= rd_ptr + 1'b1;  
        end else begin
            if(rd_en & empty)
                underflow <= 1'b1;
            else 
                underflow <= 1'b0;
        end
    end

    // count
    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            count <= 3'd0;
        end else begin
            if(({wr_en,rd_en} == 2'b10) && !full) begin
                count <= count + 1'b1;
            end else if({wr_en,rd_en} == 2'b01 && !empty) begin
                count <= count - 1'b1;
            end else if({wr_en,rd_en} == 2'b11) begin
                if(empty)
                    count <= count + 1'b1;
                else if(full)
                    count <= count - 1'b1;
                else
                    count <= count;
            end
        end
    end

    // combinational output
    assign full = (count == FIFO_DEPTH)? 1'b1: 1'b0;
    assign empty = (count == 0)? 1'b1: 1'b0;

`ifdef SIM
property reset_bahvior;
        @(posedge clk)
        (!rst_n) |=> (count == 0 && wr_ptr == 0 && rd_ptr == 0)
    endproperty

    assert property(reset_bahvior);
    cover property(reset_bahvior);

    property overflow_detection;
        @(posedge clk) disable iff(!rst_n)
        (wr_en & full) |=> (overflow == 1'b1);
    endproperty

    assert property(overflow_detection);
    cover property(overflow_detection);

    property underflow_detection;
        @(posedge clk) disable iff(!rst_n)
        (rd_en & empty) |=> (underflow == 1'b1);
    endproperty

    assert property(underflow_detection);
    cover property(underflow_detection);

    property empty_detection;
        @(posedge clk) disable iff(!rst_n)
        (count == 0) |-> (empty == 1'b1);
    endproperty

    assert property(empty_detection);
    cover property(empty_detection);

    property full_detection;
        @(posedge clk) disable iff(!rst_n)
        (count == FIFO_DEPTH) |-> (full == 1'b1);
    endproperty

    assert property(full_detection);
    cover property(full_detection);
`endif
endmodule