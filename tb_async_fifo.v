`timescale 1ns / 1ps

///// Test case module
module fifo_test_case (
    input wire clkA,
    input wire clkB,
    input wire reset,

    output wire full,
    output wire empty,
    output wire wr_en,
    output wire rd_en,
    output wire [7:0] wr_data,
    output wire [7:0] rd_data,
    output wire error
);

    wire rd_valid;
    wire [7:0] expected_data;
    wire [7:0] captured_data;

    // FIFO instance
    async_fifo fifo_inst (
        .clkA(clkA),
        .clkB(clkB),
        .reset(reset),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .rd_valid(rd_valid),
        .full(full),
        .empty(empty)
    );

    // Write FSM instance
    write_fsm write_inst (
        .clkA(clkA),
        .reset(reset),
        .full(full),
        .wr_en(wr_en),
        .wr_data(wr_data)
    );

    // Read FSM instance
    read_fsm read_inst (
        .clkB(clkB),
        .reset(reset),
        .empty(empty),
        .rd_data(rd_data),
        .rd_valid(rd_valid),
        .rd_en(rd_en),
        .error(error),
        .expected_data(expected_data),
        .captured_data(captured_data)
    );

endmodule


// Main testbench
module tb_async_fifo;

    reg reset;

    // Clock signals for three cases
    reg clkA1, clkB1;
    reg clkA2, clkB2;
    reg clkA3, clkB3;

    // Case 1 outputs: 100 MHz / 100 MHz
    wire full1, empty1, wr_en1, rd_en1, error1;
    wire [7:0] wr_data1, rd_data1;

    // Case 2 outputs: 100 MHz / 75 MHz
    wire full2, empty2, wr_en2, rd_en2, error2;
    wire [7:0] wr_data2, rd_data2;

    // Case 3 outputs: 75 MHz / 100 MHz
    wire full3, empty3, wr_en3, rd_en3, error3;
    wire [7:0] wr_data3, rd_data3;

    // Clock generation
    initial begin
        clkA1 = 0;
        clkB1 = 0;
        clkA2 = 0;
        clkB2 = 0;
        clkA3 = 0;
        clkB3 = 0;
    end

    // Case 1: 100 MHz / 100 MHz
    always #5 clkA1 = ~clkA1;
    always #5 clkB1 = ~clkB1;

    // Case 2: 100 MHz / 75 MHz
    always #5 clkA2 = ~clkA2;
    always #6.667 clkB2 = ~clkB2;

    // Case 3: 75 MHz / 100 MHz
    always #6.667 clkA3 = ~clkA3;
    always #5 clkB3 = ~clkB3;

    // Reset generation
    initial begin
        reset = 1'b1;
        #30;
        reset = 1'b0;
    end

    // FIFO test case 1
    fifo_test_case case1 (
        .clkA(clkA1),
        .clkB(clkB1),
        .reset(reset),
        .full(full1),
        .empty(empty1),
        .wr_en(wr_en1),
        .rd_en(rd_en1),
        .wr_data(wr_data1),
        .rd_data(rd_data1),
        .error(error1)
    );

    // FIFO test case 2
    fifo_test_case case2 (
        .clkA(clkA2),
        .clkB(clkB2),
        .reset(reset),
        .full(full2),
        .empty(empty2),
        .wr_en(wr_en2),
        .rd_en(rd_en2),
        .wr_data(wr_data2),
        .rd_data(rd_data2),
        .error(error2)
    );

    // FIFO test case 3
    fifo_test_case case3 (
        .clkA(clkA3),
        .clkB(clkB3),
        .reset(reset),
        .full(full3),
        .empty(empty3),
        .wr_en(wr_en3),
        .rd_en(rd_en3),
        .wr_data(wr_data3),
        .rd_data(rd_data3),
        .error(error3)
    );

    // Simulation control
    initial begin
        #10000;

        $display("==================================");
        $display("       ASYNCHRONOUS FIFO RESULTS");
        $display("==================================");

        if (error1 == 0)
            $display("Case 1 (100/100 MHz): PASS");
        else
            $display("Case 1 (100/100 MHz): FAIL");

        if (error2 == 0)
            $display("Case 2 (100/75 MHz): PASS");
        else
            $display("Case 2 (100/75 MHz): FAIL");

        if (error3 == 0)
            $display("Case 3 (75/100 MHz): PASS");
        else
            $display("Case 3 (75/100 MHz): FAIL");

        $display("==================================");

        $finish;
    end

endmodule
