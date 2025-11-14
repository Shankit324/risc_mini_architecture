`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 15:57:19
// Design Name: 
// Module Name: add_sub_32bit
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


module add_sub_32bit(
    input wire [31:0]a,
    input wire [31:0]b,
    input wire sub,
    output wire [31:0]out,
    output wire cout 
    );
    reg [31:0]temp;
    reg cin;
    wire cin0;
    wire [31:0]b1;
    
    always @(*) begin 
        if (sub == 1) begin
            temp = 32'hFFFFFFFF;
            cin = 1'b1;
        end
        else if(sub == 0) begin
            temp = 32'h00000000;
            cin = 1'b0;
        end
    end
    
    xor_32bit x321(b, temp, b1);
    
    add_16bit a161(a[15:0], b1[15:0], cin, out[15:0], cin0);
    add_16bit a162(a[31:16], b1[31:16], cin0, out[31:16], cout);
    
    
    
endmodule
