`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer:  
// Create Date: 19.12.2026 14:33:17
// Design Name: 
// Module Name: read_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Revision 0.01 - File Created
//////////////////////////////////////////////////////////////////////////////////
module read_fsm (
    input wire clkB,
    input wire reset,
    input wire empty,
    input wire [7:0] rd_data,
    input wire rd_valid,

    output wire rd_en,
    output reg error,
    output reg [7:0] expected_data,
    output reg [7:0] captured_data
);

    // FSM states
    parameter IDLE      = 2'b00;
    parameter READ      = 2'b01;
    parameter CHECK     = 2'b10;
    parameter WAIT_EMPTY = 2'b11;

    reg [1:0] state;

    // Read enable
    assign rd_en = (state == READ) && !empty;

    // FSM operation
    always @(posedge clkB or posedge reset) begin
        if (reset) begin
            state         <= IDLE;
            expected_data <= 8'h00;
            captured_data <= 8'h00;
            error         <= 1'b0;
        end
        else begin
            case (state)

                IDLE: begin
                    state <= READ;
                end

                READ: begin
                    if (empty)
                        state <= WAIT_EMPTY;
                    else if (rd_en)
                        state <= CHECK;
                end

                CHECK: begin
                    if (rd_valid) begin
                        captured_data <= rd_data;

                        if (rd_data != expected_data)
                            error <= 1'b1;

                        if (expected_data == 8'h03)
                            expected_data <= 8'h00;
                        else
                            expected_data <= expected_data + 1'b1;

                        state <= READ;
                    end
                end

                WAIT_EMPTY: begin
                    if (!empty)
                        state <= READ;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule

