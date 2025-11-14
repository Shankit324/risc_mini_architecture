`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:09:42
// Design Name: 
// Module Name: add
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


// initializing input and output variables:
// input: carry-in: c, first-bit: a, second-bit: b
// output: output-first-bit: f1, carry-out: f2
// test_bench_2 is its test file
module add(
    input a, input b, input c, output f1, output f2
    );
    wire res1, res2, res3;
    // first-bit, f1 = (a^b^c), ^: xor operation
    xor x1(f1, a, b, c);
    // carry-out, f2 = (a.b)+(b.c)+(c.a), .: and opreation, +: or operation
    and a1(res1, a, b);
    and a2(res2, b, c);
    and a3(res3, c, a);
    or b1(f2, res1, res2, res3);
    
endmodule