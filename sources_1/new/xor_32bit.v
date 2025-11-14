`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:13:43
// Design Name: 
// Module Name: xor_32bit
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


module xor_32bit(
    input wire [31:0]a,
    input wire [31:0]b,
    output wire [31:0]out
    );
    
    xor_16_bit x161(a[15:0], b[15:0], out[15:0]);
    xor_16_bit x162(a[31:16], b[31:16], out[31:16]);
    
endmodule