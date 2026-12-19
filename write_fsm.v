`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.12.2026 14:32:45
// Design Name: 
// Module Name: write_fsm
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Revision 0.01 - File Created
//////////////////////////////////////////////////////////////////////////////////
module write_fsm (
    input wire clkA,
    input wire reset,
    input wire full,
    output wire wr_en,
    output reg [7:0] wr_data
);

    // FSM states
    parameter IDLE      = 2'b00;
    parameter WRITE     = 2'b01;
    parameter WAIT_FULL = 2'b10;

    reg [1:0] state;

    // Write enable
    assign wr_en = (state == WRITE) && !full;

    // State and data update
    always @(posedge clkA or posedge reset) begin
        if (reset) begin
            state   <= IDLE;
            wr_data <= 8'h00;
        end
        else begin
            case (state)

                IDLE: begin
                    state <= WRITE;
                end

                WRITE: begin
                    if (full) begin
                        state <= WAIT_FULL;
                    end
                    else if (wr_en) begin
                        if (wr_data == 8'h03)
                            wr_data <= 8'h00;
                        else
                            wr_data <= wr_data + 1'b1;
                    end
                end

                WAIT_FULL: begin
                    if (!full)
                        state <= WRITE;
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule
