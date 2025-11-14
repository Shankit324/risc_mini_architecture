`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.09.2025 14:00:40
// Design Name: 
// Module Name: and_16_bit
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


module and_16_bit(
    input wire [15:0]a,
    input wire [15:0]b,
    output wire [15:0]out
    );
    
    and_8_bit x81(a[7:0], b[7:0], out[7:0]);
    and_8_bit x82(a[15:8], b[15:8], out[15:8]);
    
endmodule