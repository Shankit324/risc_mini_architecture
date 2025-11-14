`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09.09.2025 14:51:20
// Design Name: 
// Module Name: ham_32bit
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


module ham_32bit #(parameter WIDTH = 32)(
    input  wire [WIDTH-1:0] in,
    output wire [WIDTH-1:0] out
);
    integer i;
    reg [$clog2(WIDTH+1)-1:0] count;

    always @(*) begin
        count = 0;
        for (i = 0; i < WIDTH; i = i + 1) begin
            count = count + in[i];
        end
    end

    assign out = count;
    
endmodule
