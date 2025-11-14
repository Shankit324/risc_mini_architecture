`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.09.2025 14:05:26
// Design Name: 
// Module Name: and_8_bit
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


module and_8_bit(
    input wire [7:0]a,
    input wire [7:0]b,
    output wire [7:0]out
    );
    
    and_4_bit x41(a[3:0], b[3:0], out[3:0]);
    and_4_bit x42(a[7:4], b[7:4], out[7:4]);
    
endmodule