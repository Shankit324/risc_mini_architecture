`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.09.2025 16:38:27
// Design Name: 
// Module Name: test_bench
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


module test_bench;

reg clk;
reg reset;
wire [31:0] pc;
wire [31:0]ir;
wire [31:0]out;


control_unit cu(clk, reset, 1'b0, pc, ir, out);

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin

        // --- VCD Dump Setup ---
        // 1. Specify the VCD output file name
        $dumpfile("test_bench.vcd"); 
        // 2. Dump all signals in the module and all submodules (level 0 recursion)
        $dumpvars(0, test_bench); 

        // --- VCD Dump Setup ---
        // 1. Specify the VCD output file name
       
        // 2. Dump all signals in the module and all submodules (level 0 recursion)
     
        
        // --- Reset Sequence ---
        $display("Time=%0t: Starting simulation...", $time);
        
        // Assert reset
        reset = 1'b1;
        #20; // Hold reset for 2 clock cycles (2 * #10)

        // De-assert reset and begin operation
        reset = 1'b0;
        $display("Time=%0t: Reset de-asserted, starting instruction fetch...", $time);

        // Run the simulation for a substantial amount of time (e.g., 100 clock cycles)
        // 10ns per cycle * 100 cycles = 1000ns
        #100000; 

        // --- Simulation Finish ---
        $display("Time=%0t: Simulation finished (Primary Initial Block).", $time);
        $finish;

    end
    
// ------------------------------------
// Safety Termination Block (Backup)
// ------------------------------------
    initial begin
        // This block will run in parallel. If the primary block is blocked,
        // this guarantees the simulation will stop after 2000ns.
        #6000 $display("Time=%0t: Safety termination triggered.", $time);
      
    end

endmodule