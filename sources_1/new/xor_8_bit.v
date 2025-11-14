`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:17:25
// Design Name: 
// Module Name: xor_8_bit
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


module xor_8_bit(
    input wire [7:0]a,
    input wire [7:0]b,
    output wire [7:0]out
    );
    
    xor_4_bit x41(a[3:0], b[3:0], out[3:0]);
    xor_4_bit x42(a[7:4], b[7:4], out[7:4]);
    
endmodule
