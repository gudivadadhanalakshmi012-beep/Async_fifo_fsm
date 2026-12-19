`timescale 1ns / 1ps

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 6,
    parameter DEPTH      = 64
)(
    input  wire                  clkA,
    input  wire                  clkB,
    input  wire                  reset,

    input  wire                  wr_en,
    input  wire                  rd_en,

    input  wire [DATA_WIDTH-1:0] wr_data,
    output reg  [DATA_WIDTH-1:0] rd_data,
    output reg                   rd_valid,

    output reg                   full,
    output reg                   empty
);

    // FIFO memory
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Binary pointers (7 bits)
    reg [ADDR_WIDTH:0] wr_bin;
    reg [ADDR_WIDTH:0] rd_bin;

    // Gray code pointers
    reg [ADDR_WIDTH:0] wr_gray;
    reg [ADDR_WIDTH:0] rd_gray;

    // Synchronized pointers
    reg [ADDR_WIDTH:0] rd_gray_sync1;
    reg [ADDR_WIDTH:0] rd_gray_sync2;

    reg [ADDR_WIDTH:0] wr_gray_sync1;
    reg [ADDR_WIDTH:0] wr_gray_sync2;

    // Next pointer values
    wire [ADDR_WIDTH:0] wr_bin_next;
    wire [ADDR_WIDTH:0] rd_bin_next;

    wire [ADDR_WIDTH:0] wr_gray_next;
    wire [ADDR_WIDTH:0] rd_gray_next;

    // Write pointer calculation
    assign wr_bin_next =
        wr_bin + ((wr_en && !full) ? 1'b1 : 1'b0);

    // Read pointer calculation
    assign rd_bin_next =
        rd_bin + ((rd_en && !empty) ? 1'b1 : 1'b0);

    // Binary to Gray conversion
    assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    // Write operation
    always @(posedge clkA or posedge reset) begin
        if (reset) begin
            wr_bin  <= 0;
            wr_gray <= 0;
        end
        else begin
            if (wr_en && !full)
                mem[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;

            wr_bin  <= wr_bin_next;
            wr_gray <= wr_gray_next;
        end
    end

    // Read operation
    always @(posedge clkB or posedge reset) begin
        if (reset) begin
            rd_bin   <= 0;
            rd_gray  <= 0;
            rd_data  <= 0;
            rd_valid <= 0;
        end
        else begin
            rd_valid <= rd_en && !empty;

            if (rd_en && !empty)
                rd_data <= mem[rd_bin[ADDR_WIDTH-1:0]];

            rd_bin  <= rd_bin_next;
            rd_gray <= rd_gray_next;
        end
    end

    // Synchronize read pointer into write domain
    always @(posedge clkA or posedge reset) begin
        if (reset) begin
            rd_gray_sync1 <= 0;
            rd_gray_sync2 <= 0;
        end
        else begin
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
        end
    end

    // Synchronize write pointer into read domain
    always @(posedge clkB or posedge reset) begin
        if (reset) begin
            wr_gray_sync1 <= 0;
            wr_gray_sync2 <= 0;
        end
        else begin
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
        end
    end

    // FIFO FULL detection
    always @(posedge clkA or posedge reset) begin
        if (reset)
            full <= 1'b0;
        else
            full <= (wr_gray_next ==
                {~rd_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
                  rd_gray_sync2[ADDR_WIDTH-2:0]});
    end

    // FIFO EMPTY detection
    always @(posedge clkB or posedge reset) begin
        if (reset)
            empty <= 1'b1;
        else
            empty <= (rd_gray_next == wr_gray_sync2);
    end
endmodule
