`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:02:18
// Design Name: 
// Module Name: add_16bit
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


module add_16bit(
    input wire [15:0]a,
    input wire [15:0]b,
    input wire cin,
    output wire [15:0]out,
    output wire cout 
    );
    
    wire cin0, cin1, cin2;

    adder_4bit f0(
        .a(a[3:0]),
        .b(b[3:0]),
        .cin(cin),
        .out(out[3:0]),
        .cout(cin0)
    );
    
    adder_4bit f1(
        .a(a[7:4]),
        .b(b[7:4]),
        .cin(cin0),
        .out(out[7:4]),
        .cout(cin1)
    );
    
    adder_4bit f2(
        .a(a[11:8]),
        .b(b[11:8]),
        .cin(cin1),
        .out(out[11:8]),
        .cout(cin2)
    );
    
    adder_4bit f3(
        .a(a[15:12]),
        .b(b[15:12]),
        .cin(cin2),
        .out(out[15:12]),
        .cout(cout)
    );
      
endmodule
