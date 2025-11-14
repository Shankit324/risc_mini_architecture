// //`timescale 1ns / 1ps
// //`default_nettype none
// //// Module: memory_lookup (Instruction ROM)
// //// Description: Synchronous 32-bit Instruction Memory.
// //// *** NOTE: Memory and address size expanded to hold 64 words (256 bytes)
// //// *** to accommodate the user's 34-word Insertion Sort program.
// //module memory_lookup (
// //    input  wire clk,         // Clock signal
// //    input  wire en,          // Enable signal (active high for synchronous lookup)
// //    input  wire [9:0]  addr_i,     // 8-bit byte address (Covers 0x00 to 0xFF, 64 words)
// //    output reg  [31:0] data_o      // 32-bit data output (Registered)
// //);

// //    // 64 words of 32-bit memory (indices 0 to 63)
// //    reg [31:0] mem [63:0];

// //    // --- Memory Initialization (Insertion Sort Program - 34 Words) ---
// //    // This program implements an Insertion Sort algorithm.
// //    initial begin
// //        // Index 0 (PC=0x00)
// //        mem[0] = 32'hC0200000; // ADDI R1, R0, ARRAY_BASE (R1 holds array base address)
// //        // Index 1 (PC=0x04)
// //        mem[1] = 32'hC040000A; // ADDI R12, R0, #10 (R12 holds array size N=10)
// //        // Index 2 (PC=0x08)
// //        mem[2] = 32'hC0400001; // ADDI R2, R0, #1 (R2 holds i/outer loop counter, starts at 1)
// //        // Index 3 (PC=0x0C) - OUTER_LOOP:
// //        mem[3] = 32'hBC000003; // BR OUTER_LOOP (Redundant, used as a label marker)
// //        // Index 4 (PC=0x10)
// //        mem[4] = 32'h00C23021; // SUB R6, R12, R2 (R6 = N - i)
// //        // Index 5 (PC=0x14)
// //        mem[5] = 32'h0C600020; // BZ R6, SORT_DONE (If R6==0, finished sorting)
// //        // Index 6 (PC=0x18)
// //        mem[6] = 32'h08600020; // BMI R6, SORT_DONE (If R6<0, finished sorting)
// //        // Index 7 (PC=0x1C)
// //        mem[7] = 32'hF0C30003; // SLAI R6, R2, #3 (R6 = i * 8, assuming 8-byte elements. If 4-byte, #2. Using #3 per provided code.)
// //        // Index 8 (PC=0x20)
// //        mem[8] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[i])
// //        // Index 9 (PC=0x24)
// //        mem[9] = 32'h04860000; // LD R4, 0(R6) (R4 = array[i] - the key)
// //        // Index 10 (PC=0x28)
// //        mem[10] = 32'hC062FFFF; // ADDI R3, R2, #-1 (R3 = j/inner loop counter, starts at i-1)
// //        // Index 11 (PC=0x2C) - INNER_LOOP:
// //        mem[11] = 32'hBC00000B; // BR INNER_LOOP (Redundant, used as a label marker)
// //        // Index 12 (PC=0x30)
// //        mem[12] = 32'h08300019; // BMI R3, INSERT_KEY (If j < 0, break inner loop)
// //        // Index 13 (PC=0x34)
// //        mem[13] = 32'hF0630003; // SLAI R6, R3, #3 (R6 = j * 8)
// //        // Index 14 (PC=0x38)
// //        mem[14] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[j])
// //        // Index 15 (PC=0x3C)
// //        mem[15] = 32'h04A60000; // LD R5, 0(R6) (R5 = array[j])
// //        // Index 16 (PC=0x40)
// //        mem[16] = 32'h00A43021; // SUB R6, R5, R4 (R6 = array[j] - key)
// //        // Index 17 (PC=0x44)
// //        mem[17] = 32'h0C600019; // BMI R6, INSERT_KEY (If array[j] < key, break inner loop)
// //        // Index 18 (PC=0x48)
// //        mem[18] = 32'h08600019; // BZ R6, INSERT_KEY (If array[j] == key, break inner loop)
// //        // Index 19 (PC=0x4C)
// //        mem[19] = 32'hC0C30001; // ADDI R6, R3, #1 (R6 = j + 1)
// //        // Index 20 (PC=0x50)
// //        mem[20] = 32'hF0C60003; // SLAI R6, R6, #3 (R6 = (j + 1) * 8)
// //        // Index 21 (PC=0x54)
// //        mem[21] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[j+1])
// //        // Index 22 (PC=0x58)
// //        mem[22] = 32'h08A60000; // ST R5, 0(R6) (array[j+1] = array[j])
// //        // Index 23 (PC=0x5C)
// //        mem[23] = 32'hC063FFFF; // ADDI R3, R3, #-1 (j--)
// //        // Index 24 (PC=0x60)
// //        mem[24] = 32'hBC00000B; // BR INNER_LOOP (Go back to index 11)
// //        // Index 25 (PC=0x64) - INSERT_KEY:
// //        mem[25] = 32'hBC000019; // BR INSERT_KEY (Redundant, used as a label marker)
// //        // Index 26 (PC=0x68)
// //        mem[26] = 32'hC0C30001; // ADDI R6, R3, #1 (R6 = j + 1)
// //        // Index 27 (PC=0x6C)
// //        mem[27] = 32'hF0C60003; // SLAI R6, R6, #3 (R6 = (j + 1) * 8)
// //        // Index 28 (PC=0x70)
// //        mem[28] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[j+1])
// //        // Index 29 (PC=0x74)
// //        mem[29] = 32'h08860000; // ST R4, 0(R6) (array[j+1] = key)
// //        // Index 30 (PC=0x78)
// //        mem[30] = 32'hC0420001; // ADDI R2, R2, #1 (i++)
// //        // Index 31 (PC=0x7C)
// //        mem[31] = 32'hBC000003; // BR OUTER_LOOP (Go back to index 3)
// //        // Index 32 (PC=0x80) - SORT_DONE:
// //        mem[32] = 32'hBC000020; // BR SORT_DONE (Redundant, used as a label marker)
// //        // Index 33 (PC=0x84)
// //        mem[33] = 32'h12000000; // HALT


// //        $display("Instruction Memory Initialization Complete. Program size: 34 words.");
// //    end

// //    // --- Lookup Logic (Synchronous) ---
// //    always @(posedge clk) begin
// //        if (en) begin
// //            // Use PC[7:2] as the word address index (PC[7:0] / 4)
// //            data_o <= mem[addr_i[7:2]];
// //        end
// //    end

// //endmodule

// //`timescale 1ns / 1ps
// //`default_nettype none
// //// Module: memory_lookup (Instruction ROM)
// //// Description: Synchronous 32-bit Instruction Memory.
// //// *** NOTE: Memory and address size set to hold 64 words (256 bytes)
// //module memory_lookup (
// //    input wire clk, // Clock signal
// //    input wire en, // Enable signal (active high for synchronous lookup)
// //    input wire [9:0] addr_i, // 10-bit byte address (Covers 0x000 to 0x3FF, 64 words)
// //    output reg [31:0] data_o // 32-bit data output (Registered)
// //);

// //    // 64 words of 32-bit memory (indices 0 to 63)
// //    reg [31:0] mem [63:0];

// //    // --- Memory Initialization (Booth's Multiplication Program - 33 Words) ---
// //    initial begin
// //        // Index 0 (PC=0x00)
// //        mem[0] = 32'hC0200010; // ADDI R1, R0, #16 (Multiplicand M)
// //        // Index 1 (PC=0x04)
// //        mem[1] = 32'hC0400002; // ADDI R2, R0, #2 (Multiplier Q)
// //        // Index 2 (PC=0x08)
// //        mem[2] = 32'hC0600000; // ADDI R3, R0, #0 (Accumulator A)
// //        // Index 3 (PC=0x0C)
// //        mem[3] = 32'hC0E00000; // ADDI R7, R0, #0 (Q_[-1] bit)
// //        // Index 4 (PC=0x10)
// //        mem[4] = 32'hC0800010; // ADDI R4, R0, #16 (Counter n)
// //        // Index 5 (PC=0x14)
// //        mem[5] = 32'h00202811; // SUB R5, R0, R1 (-M)
// //        // Index 6 (PC=0x18) - BOOTH_LOOP:
// //        mem[6] = 32'hBC000006; // BR BOOTH_LOOP (Label)
// //        // Index 7 (PC=0x1C)
// //        mem[7] = 32'h1880007C; // BZ R4, END_LOOP (If counter == 0, done)
// //        // Index 8 (PC=0x20)
// //        mem[8] = 32'hC1200001; // ADDI R9, R0, #1 (Constant 1 for AND)
// //        // Index 9 (PC=0x24)
// //        mem[9] = 32'h01223018; // AND R6, R2, R9 (Get LSB of Q, R6 = Q[0])
// //        // Index 10 (PC=0x28)
// //        mem[10] = 32'h00E6401A; // XOR R8, R6, R7 (Check R6 (Q[0]) vs R7 (Q_[-1]))
// //        // Index 11 (PC=0x2C)
// //        mem[11] = 32'h1900008C; // BZ R8, SHIFT (If 00 or 11, just shift)
// //        // Index 12 (PC=0x30)
// //        mem[12] = 32'h18C00088; // BZ R6, CASE_SUB (If R6=0, must be 10 -> sub)
// //        // Index 13 (PC=0x34) - CASE_ADD: (Case 01)
// //        mem[13] = 32'hBC00000D; // BR CASE_ADD (Label)
// //        // Index 14 (PC=0x38)
// //        mem[14] = 32'h00231810; // ADD R3, R3, R1 (A = A + M)
// //        // Index 15 (PC=0x3C)
// //        mem[15] = 32'h0CC0008C; // BR SHIFT
// //        // Index 16 (PC=0x40) - CASE_SUB: (Case 10)
// //        mem[16] = 32'hBC000011; // BR CASE_SUB (Label)
// //        // Index 17 (PC=0x44)
// //        mem[17] = 32'h00A31810; // ADD R3, R3, R5 (A = A - M)
// //        // Index 18 (PC=0x48)
// //        mem[18] = 32'h0CC0008C; // BR SHIFT
// //        // Index 19 (PC=0x4C) - SHIFT:
// //        mem[19] = 32'hBC00008C; // BR SHIFT (Label)
// //        // Index 20 (PC=0x50)
// //        mem[20] = 32'hC0E60000; // ADDI R7, R6, #0 (Update Q_[-1] : R7 = R6 = Q[0])
// //        // Index 21 (PC=0x54)
// //        mem[21] = 32'h01234018; // AND R8, R3, R9 (Get LSB of A, R8 = A[0])
// //        // Index 22 (PC=0x58)
// //        mem[22] = 32'hFC630001; // SRAI R3, R3, #1 (Arithmetic shift right A)
// //        // Index 23 (PC=0x5C)
// //        mem[23] = 32'hF8420001; // SRLI R2, R2, #1 (Logical shift right Q)
// //        // Index 24 (PC=0x60)
// //        mem[24] = 32'h19000070; // BZ R8, DECREMENT (If A[0] was 0, skip OR)
// //        // Index 25 (PC=0x64)
// //        mem[25] = 32'hC1200001; // ADDI R9, R0, #1 (Constant 1)
// //        // Index 26 (PC=0x68)
// //        mem[26] = 32'hF529001F; // SLAI R9, R9, #31 (R9 = 0x80000000)
// //        // Index 27 (PC=0x6C)
// //        mem[27] = 32'h00424819; // OR R2, R2, R9 (Set MSB of Q: Q[31] = A[0])
// //        // Index 28 (PC=0x70) - DECREMENT:
// //        mem[28] = 32'hBC00001C; // BR DECREMENT (Label)
// //        // Index 29 (PC=0x74)
// //        mem[29] = 32'hC084FFFF; // ADDI R4, R4, #-1 (Counter--)
// //        // Index 30 (PC=0x78)
// //        mem[30] = 32'h0CC00018; // BR BOOTH_LOOP
// //        // Index 31 (PC=0x7C) - END_LOOP:
// //        mem[31] = 32'hBC00001F; // BR END_LOOP (Label)
// //        // Index 32 (PC=0x80)
// //        mem[32] = 32'h24000000; // HALT
        
// //        // --- End of Program ---

// //        $display("Instruction Memory Initialization Complete. Program: Booth's Algorithm. Size: 33 words.");
// //    end

// //    // --- Lookup Logic (Synchronous) ---
// //    always @(posedge clk) begin
// //        if (en) begin
// //            // Use PC[9:2] as the word address index (PC[9:0] / 4)
// //            // Note: The example module used addr_i[7:2] for a 256-byte ROM.
// //            // We use [9:2] to match the 10-bit input, supporting up to 64 words.
// //            data_o <= mem[addr_i[9:2]];
// //        end
// //    end

// //endmodule


//`timescale 1ns / 1ps
//`default_nettype none
//// Module: memory_lookup (Instruction ROM)
//// Description: Synchronous 32-bit Instruction Memory, 8 words total.
//// Reads are synchronous based on enable.
//module memory_lookup (
//    input  wire clk,         // Clock signal
//    input  wire en,          // Enable signal (active high for synchronous lookup)
//    input  wire [9:0]  addr_i,     // 5-bit byte address (Covers 0x00 to 0x1F)
//    output reg  [31:0] data_o      // 32-bit data output (Registered)
//);

//    // 8 words of 32-bit memory (indices 0 to 7)
//    reg [31:0] mem [0:7];

//    // --- Memory Initialization (Non-synthesizable, for simulation) ---
//    // This program calculates 5+4+3+2+1=15
//    initial begin
//        // PC=0
//        mem[0] = 32'hC0200005; // ADDI $1, $0, 5    (R1 = 5, counter)
//        // PC=4
//        mem[1] = 32'hC0400000; // ADDI $2, $0, 0    (R2 = 0, accumulator)
//        // PC=8 (NOP, in case of branch issues)
//        mem[2] = 32'hBC000008; // NOP
//        // PC=12 (LOOP Target)
//        mem[3] = 32'h00420810; // ADD  $2, $2, $1    (R2 = R2 + R1)
//        // PC=16
//        mem[4] = 32'hC4210001; // ADDI $1, $1, -1   (R1 = R1 - 1)
//        // PC=20
//        // --- FIXED: Correct machine code for BNE $1, $0, -3 ---
//        mem[5] = 32'h14200008; // BNE  $1, $0, -3  (Branch to PC=12 if R1 != 0)
//        // PC=24
//        mem[6] = 32'h08400000; // HALT
//        // PC=28
//        mem[7] = 32'h24000000; // HALT (dummy)

//        $display("Instruction Memory Initialization Complete. Program size: 8 words.");
//    end

//    // --- Lookup Logic (Synchronous) ---
//    always @(posedge clk) begin
//        if (en) begin
//            // Use PC[4:2] as the word address index.
//            data_o <= mem[addr_i[4:2]];
//        end
//    end

//endmodule

`timescale 1ns / 1ps
`default_nettype none
// Module: memory_lookup (Instruction ROM)
// Description: Synchronous 32-bit Instruction Memory.
// *** NOTE: Memory and address size set to hold 64 words (256 bytes)
module memory_lookup (
    input wire clk, // Clock signal
    input wire en, // Enable signal (active high for synchronous lookup)
    input wire [9:0] addr_i, // 10-bit byte address (Covers 0x000 to 0x3FF, 64 words)
    output reg [31:0] data_o // 32-bit data output (Registered)
);

    // 64 words of 32-bit memory (indices 0 to 63)
    reg [31:0] mem [63:0];

    // --- Memory Initialization (Booth's Multiplication Program - 33 Words) ---
    initial begin
        // Index 0 (PC=0x00)
        
        mem[0] = 32'hC020FFFF; // ADDI R1, R0, #16 (Multiplicand M)
        // mem[0] = 32'hC0400002; // ADDI R1, R0, #16 (Multiplicand M)
        // mem[1] = 32'h00401810; // ADDI R1, R0, #16 (Multiplicand M)
        // mem[2] = 32'hFC630001; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04)
        mem[1] = 32'h00202811; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04)
        mem[2] = 32'hF0210010; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04)
        mem[3] = 32'hF0A50010; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        mem[4] = 32'hC0400001; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        mem[5] = 32'h00401810; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        mem[6] = 32'hC0E00000; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        mem[7] = 32'hC0800010; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        mem[8] = 32'hBC000008; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        mem[9] = 32'h18800068; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04
        
        
        mem[10] = 32'hC1200001; // ADDI R1, R0, #16 (Multiplicand M)
        // Index 1 (PC=0x04)
        mem[11] = 32'h01233018; //AND R6, R3, R9

        mem[12] = 32'h00E6401A;  //XOR R8, R6, R7
        mem[13] = 32'h19000054;  //BZ R8, SHIFT
        mem[14] = 32'h18C00048;  //BZ R6, CASE_SUB
        mem[15] = 32'hBC00000D;  //CASE_ADD:
        mem[16] = 32'h00A31810;  //ADD R3, R3, R5 (correct)
        mem[17] = 32'h0CC00054;  //BR SHIFT
        mem[18] = 32'hBC000011;  //CASE_SUB:
        mem[19] = 32'h00231810;  //ADD R3, R3, R1 (correct)
        mem[20] = 32'h0CC00054;  //BR SHIFT
        mem[21] = 32'hBC000013;  //SHIFT:
        mem[22] = 32'hC0E60000;  //ADDI R7, R6, #0
        mem[23] = 32'hFC630001;  //SRAI R3, R3, #1
        mem[24] = 32'hC084FFFF;  //ADDI R4, R4, #-1
        mem[25] = 32'h0CC00020;  //BR BOOTH_LOOP
        mem[26] = 32'hBC00001F;  //END_LOOP:
        mem[27] = 32'hC1430000;  // ADD R10, R3, #0 
        mem[28] = 32'h24000000;  //HALT
        // // --- End of Program ---
        // mem[3] = 32'h24000000;  //HALT
        // // // --- End of Program ---

        $display("Instruction Memory Initialization Complete. Program: Booth's Algorithm. Size: 33 words.");
    end

    always @(*) begin
        if(en) data_o = mem[addr_i[9:0]];
    end

endmodule

//`timescale 1ns / 1ps
//`default_nettype none
//// Module: memory_lookup (Instruction ROM)
//// Description: Synchronous 32-bit Instruction Memory.
//// *** NOTE: Memory and address size expanded to hold 64 words (256 bytes)
//// *** to accommodate the user's 34-word Insertion Sort program.
//module memory_lookup (
//    input  wire clk,         // Clock signal
//    input  wire en,          // Enable signal (active high for synchronous lookup)
//    input  wire [9:0]  addr_i,     // 8-bit byte address (Covers 0x00 to 0xFF, 64 words)
//    output reg  [31:0] data_o      // 32-bit data output (Registered)
//);

//    // 64 words of 32-bit memory (indices 0 to 63)
//    reg [31:0] mem [63:0];

//    // --- Memory Initialization (Insertion Sort Program - 34 Words) ---
//    // This program implements an Insertion Sort algorithm.
//    initial begin
//        // Index 0 (PC=0x00)
//        mem[0] = 32'hC0200000; // ADDI R1, R0, ARRAY_BASE (R1 holds array base address)
//        // Index 1 (PC=0x04)
//        mem[1] = 32'hC040000A; // ADDI R12, R0, #10 (R12 holds array size N=10)
//        // Index 2 (PC=0x08)
//        mem[2] = 32'hC0400001; // ADDI R2, R0, #1 (R2 holds i/outer loop counter, starts at 1)
//        // Index 3 (PC=0x0C) - OUTER_LOOP:
//        mem[3] = 32'hBC000003; // BR OUTER_LOOP (Redundant, used as a label marker)
//        // Index 4 (PC=0x10)
//        mem[4] = 32'h00C23021; // SUB R6, R12, R2 (R6 = N - i)
//        // Index 5 (PC=0x14)
//        mem[5] = 32'h0C600020; // BZ R6, SORT_DONE (If R6==0, finished sorting)
//        // Index 6 (PC=0x18)
//        mem[6] = 32'h08600020; // BMI R6, SORT_DONE (If R6<0, finished sorting)
//        // Index 7 (PC=0x1C)
//        mem[7] = 32'hF0C30003; // SLAI R6, R2, #3 (R6 = i * 8, assuming 8-byte elements. If 4-byte, #2. Using #3 per provided code.)
//        // Index 8 (PC=0x20)
//        mem[8] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[i])
//        // Index 9 (PC=0x24)
//        mem[9] = 32'h04860000; // LD R4, 0(R6) (R4 = array[i] - the key)
//        // Index 10 (PC=0x28)
//        mem[10] = 32'hC062FFFF; // ADDI R3, R2, #-1 (R3 = j/inner loop counter, starts at i-1)
//        // Index 11 (PC=0x2C) - INNER_LOOP:
//        mem[11] = 32'hBC00000B; // BR INNER_LOOP (Redundant, used as a label marker)
//        // Index 12 (PC=0x30)
//        mem[12] = 32'h08300019; // BMI R3, INSERT_KEY (If j < 0, break inner loop)
//        // Index 13 (PC=0x34)
//        mem[13] = 32'hF0630003; // SLAI R6, R3, #3 (R6 = j * 8)
//        // Index 14 (PC=0x38)
//        mem[14] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[j])
//        // Index 15 (PC=0x3C)
//        mem[15] = 32'h04A60000; // LD R5, 0(R6) (R5 = array[j])
//        // Index 16 (PC=0x40)
//        mem[16] = 32'h00A43021; // SUB R6, R5, R4 (R6 = array[j] - key)
//        // Index 17 (PC=0x44)
//        mem[17] = 32'h0C600019; // BMI R6, INSERT_KEY (If array[j] < key, break inner loop)
//        // Index 18 (PC=0x48)
//        mem[18] = 32'h08600019; // BZ R6, INSERT_KEY (If array[j] == key, break inner loop)
//        // Index 19 (PC=0x4C)
//        mem[19] = 32'hC0C30001; // ADDI R6, R3, #1 (R6 = j + 1)
//        // Index 20 (PC=0x50)
//        mem[20] = 32'hF0C60003; // SLAI R6, R6, #3 (R6 = (j + 1) * 8)
//        // Index 21 (PC=0x54)
//        mem[21] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[j+1])
//        // Index 22 (PC=0x58)
//        mem[22] = 32'h08A60000; // ST R5, 0(R6) (array[j+1] = array[j])
//        // Index 23 (PC=0x5C)
//        mem[23] = 32'hC063FFFF; // ADDI R3, R3, #-1 (j--)
//        // Index 24 (PC=0x60)
//        mem[24] = 32'hBC00000B; // BR INNER_LOOP (Go back to index 11)
//        // Index 25 (PC=0x64) - INSERT_KEY:
//        mem[25] = 32'hBC000019; // BR INSERT_KEY (Redundant, used as a label marker)
//        // Index 26 (PC=0x68)
//        mem[26] = 32'hC0C30001; // ADDI R6, R3, #1 (R6 = j + 1)
//        // Index 27 (PC=0x6C)
//        mem[27] = 32'hF0C60003; // SLAI R6, R6, #3 (R6 = (j + 1) * 8)
//        // Index 28 (PC=0x70)
//        mem[28] = 32'h00C13020; // ADD R6, R1, R6 (R6 = &array[j+1])
//        // Index 29 (PC=0x74)
//        mem[29] = 32'h08860000; // ST R4, 0(R6) (array[j+1] = key)
//        // Index 30 (PC=0x78)
//        mem[30] = 32'hC0420001; // ADDI R2, R2, #1 (i++)
//        // Index 31 (PC=0x7C)
//        mem[31] = 32'hBC000003; // BR OUTER_LOOP (Go back to index 3)
//        // Index 32 (PC=0x80) - SORT_DONE:
//        mem[32] = 32'hBC000020; // BR SORT_DONE (Redundant, used as a label marker)
//        // Index 33 (PC=0x84)
//        mem[33] = 32'h12000000; // HALT


//        $display("Instruction Memory Initialization Complete. Program size: 34 words.");
//    end

//    // --- Lookup Logic (Synchronous) ---
//    always @(posedge clk) begin
//        if (en) begin
//            // Use PC[7:2] as the word address index (PC[7:0] / 4)
//            data_o <= mem[addr_i[7:2]];
//        end
//    end

//endmodule

// `timescale 1ns / 1ps
// `default_nettype none
// // Module: memory_lookup (Instruction ROM)
// // Description: Synchronous 32-bit Instruction Memory.
// // *** NOTE: Memory and address size set to hold 64 words (256 bytes)
// module memory_lookup (
//    input wire clk, // Clock signal
//    input wire en, // Enable signal (active high for synchronous lookup)
//    input wire [9:0] addr_i, // 10-bit byte address (Covers 0x000 to 0x3FF, 64 words)
//    output reg [31:0] data_o // 32-bit data output (Registered)
// );

//    // 64 words of 32-bit memory (indices 0 to 63)
//    reg [31:0] mem [63:0];

//    // --- Memory Initialization (Booth's Multiplication Program - 33 Words) ---
//    initial begin
//        // Index 0 (PC=0x00)
//        mem[0] = 32'hC0200010; // ADDI R1, R0, #16 (Multiplicand M)
//        // Index 1 (PC=0x04)
//        mem[1] = 32'hC0400002; // ADDI R2, R0, #2 (Multiplier Q)
//        // Index 2 (PC=0x08)
//        mem[2] = 32'hC0600000; // ADDI R3, R0, #0 (Accumulator A)
//        // Index 3 (PC=0x0C)
//        mem[3] = 32'hC0E00000; // ADDI R7, R0, #0 (Q_[-1] bit)
//        // Index 4 (PC=0x10)
//        mem[4] = 32'hC0800010; // ADDI R4, R0, #16 (Counter n)
//        // Index 5 (PC=0x14)
//        mem[5] = 32'h00202811; // SUB R5, R0, R1 (-M)
//        // Index 6 (PC=0x18) - BOOTH_LOOP:
//        mem[6] = 32'hBC000006; // BR BOOTH_LOOP (Label)
//        // Index 7 (PC=0x1C)
//        mem[7] = 32'h1880007C; // BZ R4, END_LOOP (If counter == 0, done)
//        // Index 8 (PC=0x20)
//        mem[8] = 32'hC1200001; // ADDI R9, R0, #1 (Constant 1 for AND)
//        // Index 9 (PC=0x24)
//        mem[9] = 32'h01223018; // AND R6, R2, R9 (Get LSB of Q, R6 = Q[0])
//        // Index 10 (PC=0x28)
//        mem[10] = 32'h00E6401A; // XOR R8, R6, R7 (Check R6 (Q[0]) vs R7 (Q_[-1]))
//        // Index 11 (PC=0x2C)
//        mem[11] = 32'h1900008C; // BZ R8, SHIFT (If 00 or 11, just shift)
//        // Index 12 (PC=0x30)
//        mem[12] = 32'h18C00088; // BZ R6, CASE_SUB (If R6=0, must be 10 -> sub)
//        // Index 13 (PC=0x34) - CASE_ADD: (Case 01)
//        mem[13] = 32'hBC00000D; // BR CASE_ADD (Label)
//        // Index 14 (PC=0x38)
//        mem[14] = 32'h00231810; // ADD R3, R3, R1 (A = A + M)
//        // Index 15 (PC=0x3C)
//        mem[15] = 32'h0CC0008C; // BR SHIFT
//        // Index 16 (PC=0x40) - CASE_SUB: (Case 10)
//        mem[16] = 32'hBC000011; // BR CASE_SUB (Label)
//        // Index 17 (PC=0x44)
//        mem[17] = 32'h00A31810; // ADD R3, R3, R5 (A = A - M)
//        // Index 18 (PC=0x48)
//        mem[18] = 32'h0CC0008C; // BR SHIFT
//        // Index 19 (PC=0x4C) - SHIFT:
//        mem[19] = 32'hBC00008C; // BR SHIFT (Label)
//        // Index 20 (PC=0x50)
//        mem[20] = 32'hC0E60000; // ADDI R7, R6, #0 (Update Q_[-1] : R7 = R6 = Q[0])
//        // Index 21 (PC=0x54)
//        mem[21] = 32'h01234018; // AND R8, R3, R9 (Get LSB of A, R8 = A[0])
//        // Index 22 (PC=0x58)
//        mem[22] = 32'hFC630001; // SRAI R3, R3, #1 (Arithmetic shift right A)
//        // Index 23 (PC=0x5C)
//        mem[23] = 32'hF8420001; // SRLI R2, R2, #1 (Logical shift right Q)
//        // Index 24 (PC=0x60)
//        mem[24] = 32'h19000070; // BZ R8, DECREMENT (If A[0] was 0, skip OR)
//        // Index 25 (PC=0x64)
//        mem[25] = 32'hC1200001; // ADDI R9, R0, #1 (Constant 1)
//        // Index 26 (PC=0x68)
//        mem[26] = 32'hF529001F; // SLAI R9, R9, #31 (R9 = 0x80000000)
//        // Index 27 (PC=0x6C)
//        mem[27] = 32'h00424819; // OR R2, R2, R9 (Set MSB of Q: Q[31] = A[0])
//        // Index 28 (PC=0x70) - DECREMENT:
//        mem[28] = 32'hBC00001C; // BR DECREMENT (Label)
//        // Index 29 (PC=0x74)
//        mem[29] = 32'hC084FFFF; // ADDI R4, R4, #-1 (Counter--)
//        // Index 30 (PC=0x78)
//        mem[30] = 32'h0CC00018; // BR BOOTH_LOOP
//        // Index 31 (PC=0x7C) - END_LOOP:
//        mem[31] = 32'hBC00001F; // BR END_LOOP (Label)
//        // Index 32 (PC=0x80)
//        mem[32] = 32'h24000000; // HALT
        
//        // --- End of Program ---

//        $display("Instruction Memory Initialization Complete. Program: Booth's Algorithm. Size: 33 words.");
//    end

//    // --- Lookup Logic (Synchronous) ---
//    always @(posedge clk) begin
//        if (en) begin
//            // Use PC[9:2] as the word address index (PC[9:0] / 4)
//            // Note: The example module used addr_i[7:2] for a 256-byte ROM.
//            // We use [9:2] to match the 10-bit input, supporting up to 64 words.
//            data_o <= mem[addr_i[9:2]];
//        end
//    end

// endmodule


//`timescale 1ns / 1ps
//`default_nettype none
//// Module: memory_lookup (Instruction ROM)
//// Description: Synchronous 32-bit Instruction Memory, 8 words total.
//// Reads are synchronous based on enable.
//module memory_lookup (
//    input  wire clk,         // Clock signal
//    input  wire en,          // Enable signal (active high for synchronous lookup)
//    input  wire [9:0]  addr_i,     // 5-bit byte address (Covers 0x00 to 0x1F)
//    output reg  [31:0] data_o      // 32-bit data output (Registered)
//);

//    // 8 words of 32-bit memory (indices 0 to 7)
//    reg [31:0] mem [0:7];

//    // --- Memory Initialization (Non-synthesizable, for simulation) ---
//    // This program calculates 5+4+3+2+1=15
//    initial begin
//        // PC=0
//        mem[0] = 32'hC0200005; // ADDI $1, $0, 5    (R1 = 5, counter)
//        // PC=4
//        mem[1] = 32'hC0400000; // ADDI $2, $0, 0    (R2 = 0, accumulator)
//        // PC=8 (NOP, in case of branch issues)
//        mem[2] = 32'hBC000008; // NOP
//        // PC=12 (LOOP Target)
//        mem[3] = 32'h00420810; // ADD  $2, $2, $1    (R2 = R2 + R1)
//        // PC=16
//        mem[4] = 32'hC4210001; // ADDI $1, $1, -1   (R1 = R1 - 1)
//        // PC=20
//        // --- FIXED: Correct machine code for BNE $1, $0, -3 ---
//        mem[5] = 32'h14200008; // BNE  $1, $0, -3  (Branch to PC=12 if R1 != 0)
//        // PC=24
//        mem[6] = 32'h08400000; // HALT
//        // PC=28
//        mem[7] = 32'h24000000; // HALT (dummy)

//        $display("Instruction Memory Initialization Complete. Program size: 8 words.");
//    end

//    // --- Lookup Logic (Synchronous) ---
//    always @(posedge clk) begin
//        if (en) begin
//            // Use PC[4:2] as the word address index.
//            data_o <= mem[addr_i[4:2]];
//        end
//    end

//endmodule

// `timescale 1ns / 1ps
// `default_nettype none
// // Module: memory_lookup (Instruction ROM)
// // Description: Synchronous 32-bit Instruction Memory.
// // *** NOTE: Memory and address size set to hold 64 words (256 bytes)
// module memory_lookup (
//     input wire clk, // Clock signal
//     input wire en, // Enable signal (active high for synchronous lookup)
//     input wire [9:0] addr_i, // 10-bit byte address (Covers 0x000 to 0x3FF, 64 words)
//     output reg [31:0] data_o // 32-bit data output (Registered)
// );

//     // 64 words of 32-bit memory (indices 0 to 63)
//     reg [31:0] mem [63:0];

//     // --- Memory Initialization (Booth's Multiplication Program - 33 Words) ---
//     initial begin
//         // Index 0 (PC=0x00)
        
//         mem[0] = 32'hC0600000; // ADDI R1, R0, #16 (Multiplicand M)
//         // mem[0] = 32'hC0400002; // ADDI R1, R0, #16 (Multiplicand M)
//         // mem[1] = 32'h00401810; // ADDI R1, R0, #16 (Multiplicand M)
//         // mem[2] = 32'hFC630001; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04)
//         mem[1] = 32'hC0800005; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04)
//         mem[2] = 32'hC0A00018; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04)
//         mem[3] = 32'hBC000000; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
//         mem[4] = 32'h04C50000; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
//         mem[5] = 32'hC1460000;
//         mem[6] = 32'h00E60001; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
//         mem[7] = 32'h00671810; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
//         mem[8] = 32'hC0A50008; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
//         mem[9] = 32'hC4840001; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
//         mem[10] = 32'h1480000C; // ADDI R1, R0, #16 (Multiplicand M)
//         // Index 1 (PC=0x04
        
//         mem[11] = 32'hC1430000;  // ADD R10, R3, #0 
//         mem[12] = 32'h24000000;  //HALT
//         // // --- End of Program ---
//         // mem[3] = 32'h24000000;  //HALT
//         // // // --- End of Program ---

//         $display("Instruction Memory Initialization Complete. Program: Booth's Algorithm. Size: 33 words.");
//     end

//     always @(*) begin
//         if(en) data_o = mem[addr_i[9:0]];
//     end

// endmodule

