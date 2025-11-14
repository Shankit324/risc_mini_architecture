`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.09.2025 13:57:59
// Design Name: 
// Module Name: shift_32bit
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module shift_32bit(
    input  wire [31:0] in_data,
    input  wire [4:0] shift_amt,
    input  wire shift_dir,        // 0: left, 1: right
    input  wire shift_type,       // 0: logical, 1: arithmetic
    output reg  [31:0] out_data
);

    always @(*) begin
        case ({shift_dir, shift_type})
            2'b00: out_data = in_data << shift_amt;  // Logical Left
            2'b01: out_data = in_data <<< shift_amt; // Arithmetic Left
            2'b10: out_data = in_data >> shift_amt;  // Logical Right
            2'b11: out_data = $signed(in_data) >>> shift_amt; // Arithmetic Right
            default: out_data = in_data;
        endcase
    end

endmodule

