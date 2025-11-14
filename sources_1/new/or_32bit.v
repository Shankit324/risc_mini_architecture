`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.09.2025 14:08:07
// Design Name: 
// Module Name: or_32bit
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


module or_32bit(
    input wire [31:0]a,
    input wire [31:0]b,
    output wire [31:0]out
    );
    
    or_16_bit x161(a[15:0], b[15:0], out[15:0]);
    or_16_bit x162(a[31:16], b[31:16], out[31:16]);
    
endmodule
