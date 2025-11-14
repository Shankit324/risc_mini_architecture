`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.09.2025 14:03:45
// Design Name: 
// Module Name: and_4_bit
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


module and_4_bit(
    input wire [3:0]a,
    input wire [3:0]b,
    output wire [3:0]out
    );
    
    and x1(out[0], a[0], b[0]);
    and x2(out[1], a[1], b[1]);
    and x3(out[2], a[2], b[2]);
    and x4(out[3], a[3], b[3]); 
    
endmodule
