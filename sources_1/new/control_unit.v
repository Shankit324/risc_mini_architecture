`timescale 1ns / 1ps
`default_nettype none 
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03.09.2025
// Design Name:
// Module Name: control_unit
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Revision 0.01 - File Created
// Revision 0.02 - Corrected FSM, ALU logic, register addressing, and branch logic.
// Revision 0.03 - Moved pre-processor `define directives to top of file.
// Revision 0.04 - FIXED register wiring to match custom instruction format.
// Revision 0.05 - FIXED tmrb2 wiring for BNE and PC calculation in WAIT_BRANCH.
//
//////////////////////////////////////////////////////////////////////////////////

import memory_pkg::*;

module control_unit (
    input wire clk,
    input wire reset,
    input wire display, // This input is not used in this implementation
    output reg [31:0] pc,
    output wire [31:0] ir,
    output reg [31:0] out // Final result from register bank
);

    always @(*) begin
        if(reset) begin
            // Index 0 (PC=0x00)
       memArray[0] = 32'hC0200010; // ADDI R1, R0, #16 (Multiplicand M)
       // ArrayIndex 1 (PC=0x04)
       memArray[1] = 32'hC0400002; // ADDI R2, R0, #2 (Multiplier Q)
       // ArrayIndex 2 (PC=0x08)
       memArray[2] = 32'hC0600000; // ADDI R3, R0, #0 (Accumulator A)
       // ArrayIndex 3 (PC=0x0C)
       memArray[3] = 32'hC0E00000; // ADDI R7, R0, #0 (Q_[-1] bit)
       // ArrayIndex 4 (PC=0x10)
       memArray[4] = 32'hC0800010; // ADDI R4, R0, #16 (Counter n)
       // ArrayIndex 5 (PC=0x14)
       memArray[5] = 32'h00202811; // SUB R5, R0, R1 (-M)
       // ArrayIndex 6 (PC=0x18) - BOOTH_LOOP:
       memArray[6] = 32'hBC000006; // BR BOOTH_LOOP (Label)
       // ArrayIndex 7 (PC=0x1C)
       memArray[7] = 32'h1880007C; // BZ R4, END_LOOP (If counter == 0, done)
       // ArrayIndex 8 (PC=0x20)
       memArray[8] = 32'hC1200001; // ADDI R9, R0, #1 (Constant 1 for AND)
       // ArrayIndex 9 (PC=0x24)
       memArray[9] = 32'h01223018; // AND R6, R2, R9 (Get LSB of Q, R6 = Q[0])
       // ArrayIndex 10 (PC=0x28)
       memArray[10] = 32'h00E6401A; // XOR R8, R6, R7 (Check R6 (Q[0]) vs R7 (Q_[-1]))
       // ArrayIndex 11 (PC=0x2C)
       memArray[11] = 32'h1900008C; // BZ R8, SHIFT (If 00 or 11, just shift)
       // ArrayIndex 12 (PC=0x30)
       memArray[12] = 32'h18C00088; // BZ R6, CASE_SUB (If R6=0, must be 10 -> sub)
       // ArrayIndex 13 (PC=0x34) - CASE_ADD: (Case 01)
       memArray[13] = 32'hBC00000D; // BR CASE_ADD (Label)
       // ArrayIndex 14 (PC=0x38)
       memArray[14] = 32'h00231810; // ADD R3, R3, R1 (A = A + M)
       // ArrayIndex 15 (PC=0x3C)
       memArray[15] = 32'h0CC0008C; // BR SHIFT
       // ArrayIndex 16 (PC=0x40) - CASE_SUB: (Case 10)
       memArray[16] = 32'hBC000011; // BR CASE_SUB (Label)
       // ArrayIndex 17 (PC=0x44)
       memArray[17] = 32'h00A31810; // ADD R3, R3, R5 (A = A - M)
       // ArrayIndex 18 (PC=0x48)
       memArray[18] = 32'h0CC0008C; // BR SHIFT
       // ArrayIndex 19 (PC=0x4C) - SHIFT:
       memArray[19] = 32'hBC00008C; // BR SHIFT (Label)
       // ArrayIndex 20 (PC=0x50)
       memArray[20] = 32'hC0E60000; // ADDI R7, R6, #0 (Update Q_[-1] : R7 = R6 = Q[0])
       // ArrayIndex 21 (PC=0x54)
       memArray[21] = 32'h01234018; // AND R8, R3, R9 (Get LSB of A, R8 = A[0])
       // ArrayIndex 22 (PC=0x58)
       memArray[22] = 32'hFC630001; // SRAI R3, R3, #1 (Arithmetic shift right A)
       // ArrayIndex 23 (PC=0x5C)
       memArray[23] = 32'hF8420001; // SRLI R2, R2, #1 (Logical shift right Q)
       // ArrayIndex 24 (PC=0x60)
       memArray[24] = 32'h19000070; // BZ R8, DECREMENT (If A[0] was 0, skip OR)
       // ArrayIndex 25 (PC=0x64)
       memArray[25] = 32'hC1200001; // ADDI R9, R0, #1 (Constant 1)
       // ArrayIndex 26 (PC=0x68)
       memArray[26] = 32'hF529001F; // SLAI R9, R9, #31 (R9 = 0x80000000)
       // ArrayIndex 27 (PC=0x6C)
       memArray[27] = 32'h00424819; // OR R2, R2, R9 (Set MSB of Q: Q[31] = A[0])
       // ArrayIndex 28 (PC=0x70) - DECREMENT:
       memArray[28] = 32'hBC00001C; // BR DECREMENT (Label)
       // ArrayIndex 29 (PC=0x74)
       memArray[29] = 32'hC084FFFF; // ADDI R4, R4, #-1 (Counter--)
       // ArrayIndex 30 (PC=0x78)
       memArray[30] = 32'h0CC00018; // BR BOOTH_LOOP
       // ArrayIndex 31 (PC=0x7C) - END_LOOP:
       memArray[31] = 32'hBC00001F; // BR END_LOOP (Label)
       // ArrayIndex 32 (PC=0x80)
       memArray[32] = 32'h24000000; // HALT
        end
    end

    // --- Opcode Definitions ---
    `define R_TYPE 6'b000000
    `define BPL 6'b000101
    `define BR 6'b000011
    `define BZ 6'b000110
    `define BMI 6'b000100
    `define HALT 6'b001001
    `define CALL 6'b101111
    `define NOP 6'b001010
    `define LUI 6'b100000 
    `define LOAD 6'b000001
    `define STORE 6'b000010
    `define ADDI  6'b110000
    `define SUBI  6'b110001
    `define ANDI  6'b111000
    `define ORI   6'b111001
    `define XORI  6'b111010
    `define NORI  6'b111011
    `define SLTI  6'b101000
    `define SLI 6'b111100
    `define SRLI 6'b111110
    `define SRAI 6'b111111
    `define NOTI 6'b100100

    // --- Funct Code Definitions (for R-Type) ---
    `define ADD  6'b010000
    `define SUB  6'b010001
    `define AND  6'b011000
    `define OR   6'b011001
    `define XOR  6'b011010
    `define NOR  6'b011011
    `define SLT  6'b001000
    `define SL 6'b011100
    `define SRL 6'b011110
    `define SRA 6'b011111
    `define HAM 6'b000001
    `define NOT 6'b000100

    // --- State encoding ---
    parameter FETCH = 4'b0000;
    parameter WAIT_MEM = 4'b0001;
    parameter DECODE = 4'b0010;
    parameter EXECUTE = 4'b0011;
    parameter WAIT_ALU = 4'b0100;
    parameter WAIT_BRANCH = 4'b0101;
    parameter ACKNOWLEDGE_RB = 4'b0110;
    parameter DONE = 4'b0111;
    parameter WAIT_LOAD_STORE = 4'b1000;
    parameter WAIT_RT = 4'b1001;

    // --- FSM Registers ---
    reg [3:0] current_state, next_state;

    // --- PC and Instruction ROM ---
    reg enable_rom, enable_load_store, enable_reg_transfer, rt_flag;
    wire [31:0] temp1, temp2, temp3;
    reg [31:0] pc_next;

    // --- Decoder Outputs ---
    reg [5:0] alu_control_code; // 6-bit code for top_module_rb
    reg [4:0] dest_reg_addr; // 5-bit destination register address
    reg write_enable_rb; // Write enable for register bank
    reg [31:0] pc_plus_4; // PC + 4

    // --- Control Signals ---
    reg rbExecute, compare;
    wire [31:0] compare_out;
    wire rb_done, compare_done, ls_done, rt_done;

    // Instruction ROM: synchronous read
    // blk_mem_gen_0 instr_rom (
    //     .clka(clk),
    //     .ena(enable_rom),
    //     .addra(pc[11:2]), // Assumes 8-word ROM (PC[4:2] is index)
    //     .douta(ir)
    // );

    memory_lookup instr_rom (
        .clk(clk),
        .en(enable_rom),
        .addr_i(pc[11:2]), // Assumes 8-word ROM (PC[4:2] is index)
        .data_o(ir)
    );

    // Register bank instance 1 (Main ALU)
    // --- FIXED: Wiring based on custom format ---
    top_module_rb tm_rb (
        .clk(clk),
        .reset(reset),
        .writeEnable(write_enable_rb), // Controlled by decoder
        .direct(1'b0),
        .imm(ir[15:0]), // Immediate value for I-types
        .ALUopcode(alu_control_code), // 6-bit control code from decoder
        .registerAddrX(dest_reg_addr), // Destination (set by decoder)
        .registerAddrY(ir[20:16]), // Source 1
        .registerAddrZ(ir[25:21]), // Source 2 (for R-Type)
        .writeData(32'h0),
        .execute_pulse(rbExecute),
        .result(temp1),
        .done(rb_done)
    );

    // Register bank instance 2 (compare for branch)
    // --- FIXED: Wiring based on custom format (compares Src1 and Src2) ---
    top_module_rb tmrb2(
        .clk(clk),
        .reset(reset),
        .writeEnable(1'b0), // Compare op doesn't write back
        .direct(1'b0),
        .imm(16'b0),
        .ALUopcode(6'b010001), // R-type SUB (fn=10, sel=001, type=0)
        .registerAddrX(5'b0), // No destination
        // --- BUG 1 FIX: Compare rs (ir[25:21]) and rt (ir[20:16]) ---
        .registerAddrY(ir[25:21]), // Source 1 (rs)
        .registerAddrZ(ir[20:16]), // Source 2 (rt)
        // --- End of BUG 1 FIX ---
        .writeData(32'b0),
        .execute_pulse(compare),
        .result(compare_out),
        .done(compare_done)
    );

    load_store ls(
        .clk(clk),
        .btn_reset(reset),
        .btn_execute(enable_load_store),
        .opcode(alu_control_code),
        .offset(ir[15:0]),
        .rs1(ir[25:21]),
        .rs2(ir[20:16]),
        .out(temp2),
        .done(ls_done)
    );

    reg_transfer rt(
        .clk(clk),
        .reset(reset),
        .execute_pulse(enable_reg_transfer),
        .flag(rt_flag),
        .regAddrX(ir[25:21]),
        .regAddrY(ir[20:16]),
        .regAddrZ(ir[15:11]),
        .out(temp3),
        .done(rt_done)
    );

    // --- Combinational Decoder ---
    // Decodes the instruction (ir) to generate control signals
    always @(*) begin
        // Default values
        write_enable_rb = 1'b0;
        dest_reg_addr = 5'b0;
        alu_control_code = 6'b0; // NOP

        case (ir[31:26]) // Decode on OPCODE
            `R_TYPE: begin // R-type instructions
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[15:11]; // FIXED: Destination is ir[25:21]

                case (ir[5:0]) // Decode on FUNCT
                    `ADD: alu_control_code = 6'b010000; // fn=10, sel=000, R
                    `SUB: alu_control_code = 6'b010001; // fn=10, sel=001, R
                    `AND: alu_control_code = 6'b011000; // fn=11, sel=000, R
                    `OR: alu_control_code = 6'b011001; // fn=11, sel=001, R
                    `XOR: alu_control_code = 6'b011010; // fn=11, sel=010, R
                    `NOR: alu_control_code = 6'b011011; // fn=11, sel=011, R
                    `SLT: alu_control_code = 6'b001000; // fn=01, sel=000, R
                    `SL: alu_control_code = 6'b011100;
                    `SRL: alu_control_code = 6'b011110;
                    `SRA: alu_control_code = 6'b011111;
                    `HAM: alu_control_code = 6'b000001;
                    `NOT: alu_control_code = 6'b000100;
                    // Add other R-type functs here
                    default: begin
                        alu_control_code = 6'b0; // Unknown R-type is NOP
                        write_enable_rb = 1'b0;
                    end
                endcase
            end

            `ADDI: begin // I-type ADDI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b110000; // fn=10, sel=000, I-type=1
            end

            `SUBI: begin // I-type SUBI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b110001; // fn=10, sel=000, I-type=1
            end

            `LUI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b100000; // fn=00, sel=000, I-type=1
            end

            `ANDI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111000;
            end

            `ORI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111001;
            end

            `XORI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111010;
            end

            `NORI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111011;
            end

            `SLTI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b101000;
            end

            `SLI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111100;
            end

            `SRLI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111110;
            end

            `SRAI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b111111;
            end

         `NOTI: begin // I-type LUI
                write_enable_rb = 1'b1;
                dest_reg_addr = ir[25:21]; // FIXED: Destination is ir[25:21]
                alu_control_code = 6'b100100;
            end

            // Add other I-type opcodes here (e.g., SUBI, ANDI, etc.)

            `BPL: begin // Branch (no write)
                write_enable_rb = 1'b0;
            end

            `BMI: begin // Branch (no write)
                write_enable_rb = 1'b0;
            end

            `BR: begin // Branch (no write)
                write_enable_rb = 1'b0;
            end

            `BZ: begin // Branch (no write)
                write_enable_rb = 1'b0;
            end

            `HALT: begin // Halt (no write)
                write_enable_rb = 1'b0;
            end

            `LOAD: begin
                alu_control_code = 000001;
                write_enable_rb = 1'b0;
            end

            `STORE: begin
                alu_control_code = 000010;
                write_enable_rb = 1'b0;
            end

            `CALL: begin // NOP (no write)
                write_enable_rb = 1'b0;
            end

            `NOP: begin // NOP (no write)
                write_enable_rb = 1'b0;
            end

            default: begin // Unknown opcode is NOP
                write_enable_rb = 1'b0;
            end
        endcase
    end

    // --- Sequential Logic Block (FSM) ---
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pc <= 32'h00000000;
            current_state <= FETCH;
        end else begin
            pc <= pc_next; // Update PC
            current_state <= next_state;
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            out <= 32'h00000000;
        end else begin
            if (rb_done) begin
                out <= temp1;
            end 
            else if (ls_done) begin
                out <= temp2;
            end
            else if(rt_done) begin
                out <= temp3;
            end 
        end
    end

    always @(*) begin
        if(ir[31:26] == 6'b0) rt_flag = 1'b1;
        else rt_flag = 1'b0;
    end

    // --- Combinational Logic Block (FSM Next State and Outputs) ---
    always @(*) begin
        // Default assignments
        next_state = current_state;
        rbExecute = 1'b0;
        compare = 1'b0;
        enable_rom = 1'b0;
        enable_load_store = 1'b0;
        enable_reg_transfer = 1'b0;
        pc_next = pc;
        pc_plus_4 = pc + 4;

        case (current_state)
            FETCH: begin
                enable_rom = 1'b1; // Enable ROM read
                pc_next = pc; // Hold PC
                next_state = WAIT_MEM;
            end

            WAIT_MEM: begin
                // ROM read is synchronous, takes 1 cycle.
                // Instruction is now in 'ir'
                next_state = DECODE;
            end

            DECODE: begin
                // Decoder always@ block is handling control signals
                case (ir[31:26]) // Decode on OPCODE
                    `R_TYPE: next_state = EXECUTE;
                    `ADDI: next_state = EXECUTE;
                    `SUBI: next_state = EXECUTE;
                    `LUI: next_state = EXECUTE;
                    `ANDI: next_state = EXECUTE;
                    `ORI: next_state = EXECUTE;
                    `XORI: next_state = EXECUTE;
                    `NORI: next_state = EXECUTE;
                    `SLTI: next_state = EXECUTE;
                    `SLI: next_state = EXECUTE;
                    `SRLI: next_state = EXECUTE;
                    `SRAI: next_state = EXECUTE;
                    `NOTI: next_state = EXECUTE;
                    // Add other ALU-based I-types here

                    `BPL: begin
                        compare = 1'b1;
                        next_state = WAIT_BRANCH;
                    end

                    `BMI: begin
                        compare = 1'b1;
                        next_state = WAIT_BRANCH;
                    end

                    `BZ: begin
                        compare = 1'b1;
                        next_state = WAIT_BRANCH;
                    end

                    `BR: begin
                        pc_next = {{16{ir[15]}}, ir[15:0]};
                        next_state = FETCH;
                    end

                    `LOAD: begin
                        enable_load_store = 1'b1;
                        next_state = WAIT_LOAD_STORE;
                    end

                    `STORE: begin
                        enable_load_store = 1'b1;
                        next_state = WAIT_LOAD_STORE;
                    end

                    `HALT: begin
                        next_state = DONE;
                    end

                    `CALL: begin
                        pc_next = pc_plus_4;
                        next_state = FETCH;
                    end

                    `NOP: begin
                        pc_next = pc_plus_4;
                        next_state = FETCH;
                    end

                    default: begin // Unknown instruction
                        next_state = DONE;
                    end
                endcase
            end

            EXECUTE: begin
                rbExecute = 1'b1; // Pulse to start top_module_rb FSM
                next_state = WAIT_ALU;
            end

            WAIT_RT: begin
                enable_reg_transfer = 1'b1;
                if(rt_done) next_state = ACKNOWLEDGE_RB;
                else next_state = WAIT_RT;
            end

            WAIT_ALU: begin
                rbExecute = 1'b0; // De-assert pulse
                if (rb_done) begin
                    next_state = ACKNOWLEDGE_RB;
                end else begin
                    next_state = WAIT_ALU;
                end
            end

            ACKNOWLEDGE_RB: begin
                // Handshake complete
                pc_next = pc_plus_4; // Increment PC
                next_state = FETCH;
            end

            WAIT_BRANCH: begin
                compare = 1'b1; // Keep pulse high
                if (compare_done) begin
                    // BPL 
                    if (ir[31:26] == `BPL && compare_out != 32'h00000000 && compare_out[31] == 1'b0) begin
                        pc_next = {{16{ir[15]}}, ir[15:0]};
                    end else if (ir[31:26] == `BMI && compare_out != 32'h00000000 && compare_out[31] == 1'b1) begin
                        pc_next = {{16{ir[15]}}, ir[15:0]};
                    end else if (ir[31:26] == `BZ && compare_out == 32'h00000000) begin
                        pc_next = {{16{ir[15]}}, ir[15:0]};
                    end else begin
                        pc_next = pc_plus_4;
                    end
                    next_state = FETCH;
                end else begin
                    next_state = WAIT_BRANCH;
                end
            end

            WAIT_LOAD_STORE: begin
                enable_load_store = 1'b1;
                if(ls_done) next_state = ACKNOWLEDGE_RB;
                else next_state = WAIT_LOAD_STORE;
            end

            DONE: begin
                pc_next = pc; // Halt PC
                next_state = DONE;
            end

            default: begin
                pc_next = pc;
                next_state = DONE;
            end
        endcase
    end

    // assign out = (current_state == WAIT_LOAD_STORE) ? temp2 : temp1;

endmodule
