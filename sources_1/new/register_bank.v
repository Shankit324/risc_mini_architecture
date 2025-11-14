`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 07.10.2025 15:16:45
// Design Name:
// Module Name: register_bank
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

// <-- ADDED: Import the package to get the global 'registers' array
import register_pkg::*;

module register_bank(
    input wire clk,
    input wire reset,
    input wire writeEnable,
    input wire [4:0] writeAddr, // <-- FIXED: 4-bit to 5-bit
    input wire [31:0] writeData,
    input wire [4:0] readAddr1, // <-- FIXED: 4-bit to 5-bit
    input wire [4:0] readAddr2, // <-- FIXED: 4-bit to 5-bit
    output wire [31:0] readData1,
    output wire [31:0] readData2
    );
    integer i; // <-- ADDED: For reset loop
    // reg [31:0] registers[31:0];
    // <-- FIXED: Check 5'b0 for $zero register
    assign readData1 = (readAddr1 == 5'b00000)? 32'b0:registers[readAddr1];
    assign readData2 = (readAddr2 == 5'b00000)? 32'b0:registers[readAddr2];
   
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            // <-- FIXED: Use a loop to reset all 32 registers
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'h00000000;
            end
        end
        // <-- FIXED: Check 5'h0 to protect $zero register
        else if(writeEnable && writeAddr != 5'h0) begin
            registers[writeAddr] <= writeData;
        end
    end
   
endmodule