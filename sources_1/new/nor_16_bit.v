`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.09.2025 14:13:24
// Design Name: 
// Module Name: nor_16_bit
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


module nor_16_bit(
    input wire [15:0]a,
    input wire [15:0]b,
    output wire [15:0]out
    );
    
    wire [15:0]temp;
    or_16_bit o167(a, b, temp);
    xor_16_bit x167(temp, 16'hFFFF, out);
    
endmodule
