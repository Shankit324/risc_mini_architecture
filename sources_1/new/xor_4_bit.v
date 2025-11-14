`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:18:15
// Design Name: 
// Module Name: xor_4_bit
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


module xor_4_bit(
    input wire [3:0]a,
    input wire [3:0]b,
    output wire [3:0]out
    );
    
    xor x1(out[0], a[0], b[0]);
    xor x2(out[1], a[1], b[1]);
    xor x3(out[2], a[2], b[2]);
    xor x4(out[3], a[3], b[3]); 
    
endmodule
