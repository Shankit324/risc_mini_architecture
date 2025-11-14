`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.10.2025 14:16:41
// Design Name: 
// Module Name: memory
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

// <-- ADDED: Import the package to get the global 'memArray'
import memory_pkg::*;

module memory(
    input wire clk,
    input wire writeEnable,
    input wire readEnable,
    input wire [31:0]Addr,
    input wire [31:0]memWriteVal,
    output reg [31:0]out
);

    // reg [31:0]memArray[1023:0];
    wire [9:0] word_addr = Addr[9:0];
    
    always @(*) begin
        if(writeEnable) begin
            memArray[word_addr] = memWriteVal;
        end 
        else if(readEnable) begin
            out = memArray[word_addr];
        end
    end

endmodule
