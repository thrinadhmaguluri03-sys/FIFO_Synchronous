module sync_fifo_optimized(
    input clk,
    input rst_n,
    input wr_en,
    input rd_en,
    input [7:0] data_in,
    output reg [7:0] data_out,
    output full,
    output empty
);
reg [7:0] mem [0:15];
reg [4:0] wr_ptr;
reg [4:0] rd_ptr;
// Internal control signals
wire write_enable;
wire read_enable;
// FIFO status
assign empty = (wr_ptr == rd_ptr);
assign full = (wr_ptr[4] != rd_ptr[4]) &&
              (wr_ptr[3:0] == rd_ptr[3:0]);
// Enable operations only when valid
assign write_enable = wr_en && !full;
assign read_enable  = rd_en && !empty;
// Memory write
always @(posedge clk) begin
    if (rst_n && write_enable)
        mem[wr_ptr[3:0]] <= data_in;
end
// Write pointer
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        wr_ptr <= 5'd0;
    else if (write_enable)
        wr_ptr <= wr_ptr + 1'b1;
end
// Read pointer
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        rd_ptr <= 5'd0;
    else if (read_enable)
        rd_ptr <= rd_ptr + 1'b1;
end
// Data output
always @(posedge clk or negedge rst_n) begin
    if (!rst_n)
        data_out <= 8'd0;
    else if (read_enable)
        data_out <= mem[rd_ptr[3:0]];
end
endmodule