`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:07:35
// Design Name: 
// Module Name: adder_4bit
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


module adder_4bit(
    input wire [3:0]a,
    input wire [3:0]b,
    input wire cin,
    output wire [3:0]out,
    output wire cout
    );
    wire cin0, cin1, cin2;

    add f0(
        .a(a[0]),
        .b(b[0]),
        .c(cin),
        .f1(out[0]),
        .f2(cin0)
    );
    
    add f1(
        .a(a[1]),
        .b(b[1]),
        .c(cin0),
        .f1(out[1]),
        .f2(cin1)
    );
    
    add f2(
        .a(a[2]),
        .b(b[2]),
        .c(cin1),
        .f1(out[2]),
        .f2(cin2)
    );
    
    add f3(
        .a(a[3]),
        .b(b[3]),
        .c(cin2),
        .f1(out[3]),
        .f2(cout)
    );
    
endmodule
