`timescale 1ns / 1ps

module sync_fifo_optimized_tb;
reg clk, rst_n;
reg wr_en, rd_en;
reg [7:0] data_in;
wire [7:0] data_out;
wire full, empty;
integer i;
integer errors;
integer count;
integer model_wr;
integer model_rd;
reg [7:0] model_mem [0:15];
// DUT
sync_fifo_optimized uut (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty)
);
// Clock: 10 ns period
always #5 clk = ~clk;
// Apply one clock cycle and check results
task step;
    input w;
    input r;
    input [7:0] din;
    reg expected_write;
    reg expected_read;
    reg [7:0] expected_data;
    begin
        @(negedge clk);
        wr_en = w;
        rd_en = r;
        data_in = din;
        expected_write = w && (count < 16);
        expected_read  = r && (count > 0);
        if (expected_read)
            expected_data = model_mem[model_rd];
        @(posedge clk);
        // Let nonblocking assignments complete
        #1;
        if (expected_write) begin
            model_mem[model_wr] = din;
            model_wr = (model_wr + 1) % 16;
        end
        if (expected_read) begin
            if (data_out !== expected_data) begin
                $display("ERROR: Expected=%d Got=%d",
                         expected_data, data_out);
                errors = errors + 1;
            end
            model_rd = (model_rd + 1) % 16;
        end
        count = count + expected_write - expected_read;
        if (full !== (count == 16)) begin
            $display("ERROR: Full flag incorrect");
            errors = errors + 1;
        end
        if (empty !== (count == 0)) begin
            $display("ERROR: Empty flag incorrect");
            errors = errors + 1;
        end
        $display(
            "Time=%0t WR=%b RD=%b IN=%d OUT=%d COUNT=%d FULL=%b EMPTY=%b",
            $time, wr_en, rd_en, data_in,
            data_out, count, full, empty
        );
    end
endtask
initial begin
    clk = 0;
    rst_n = 0;
    wr_en = 0;
    rd_en = 0;
    data_in = 0;
    errors = 0;
    count = 0;
    model_wr = 0;
    model_rd = 0;
    // RESET
    #12;
    rst_n = 1;
    // TEST 1: Write 4 values
    $display("TEST 1: WRITE");
    step(1, 0, 8'd10);
    step(1, 0, 8'd20);
    step(1, 0, 8'd30);
    step(1, 0, 8'd40);
    // TEST 2: Read 4 values
    $display("TEST 2: READ");
    repeat(4)
        step(0, 1, 8'd0);
    // TEST 3: Fill FIFO
    $display("TEST 3: FULL CONDITION");
    for (i = 0; i < 16; i = i + 1)
        step(1, 0, i + 1);
    // TEST 4: Overflow attempt
    $display("TEST 4: OVERFLOW");
    step(1, 0, 8'd99);
    // TEST 5: Simultaneous read/write when full
    $display("TEST 5: FULL WITH BOTH ENABLES");
    step(1, 1, 8'd77);
    // TEST 6: Simultaneous read/write
    $display("TEST 6: SIMULTANEOUS OPERATIONS");
    step(1, 1, 8'd55);
    step(1, 1, 8'd66);
    // TEST 7: Read remaining values
    $display("TEST 7: EMPTY CONDITION");
    repeat(15)
        step(0, 1, 8'd0);
    // TEST 8: Underflow attempt
    $display("TEST 8: UNDERFLOW");
    step(0, 1, 8'd0);
    // TEST 9: Pointer wraparound
    $display("TEST 9: POINTER WRAPAROUND");
    for (i = 0; i < 20; i = i + 1) begin
        step(1, 0, i + 100);
        step(0, 1, 8'd0);
    end
    if (errors == 0)
        $display("ALL FIFO TESTS PASSED");
    else
        $display("FIFO TEST FAILED: %0d ERRORS", errors);
    $finish;
end
endmodule