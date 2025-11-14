`timescale 1ns / 1ps
`default_nettype none

module top_module_rb(
    input  wire        clk,
    input  wire        reset,
    input  wire        writeEnable,
    input  wire        direct,
    input  wire [15:0] imm,
    input  wire [5:0]  ALUopcode,
    input  wire [4:0]  registerAddrX,
    input  wire [4:0]  registerAddrY,
    input  wire [4:0]  registerAddrZ,
    input  wire [31:0] writeData,
    input  wire        execute_pulse,
    output reg  [31:0] result,
    output reg         done
    );

    wire [31:0] registerY_out, registerZ_out, alu_res;

    reg  [31:0] operandZ;
    reg         regWrite;

    reg  [1:0]  current_state, next_state;

    // Registered versions for stable write & done pulse
    reg [31:0]  result_reg;
    reg         done_reg;

    parameter IDLE      = 2'b00;
    parameter EXECUTE   = 2'b01;
    parameter WRITE_BACK= 2'b10;
    parameter HALT      = 2'b11;

    register_bank rb(
        .clk(clk),
        .reset(reset),
        .writeEnable(regWrite),
        .writeAddr(registerAddrX),
        .writeData(result_reg),    // use registered result for write
        .readAddr1(registerAddrY),
        .readAddr2(registerAddrZ),
        .readData1(registerY_out),
        .readData2(registerZ_out)
    );

    alu_wrapper alu(
        .a(registerY_out),
        .b(operandZ),
        .sel(ALUopcode[2:0]),
        .fn(ALUopcode[4:3]),
        .out(alu_res)
    );

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= IDLE;
            result_reg    <= 32'd0;
            done_reg      <= 1'b0;
        end else begin
            current_state <= next_state;

            // Default: clear one-cycle done pulse
            done_reg <= 1'b0;

            // Latch result when entering WRITE_BACK (register the output)
            if (next_state == EXECUTE) begin
                if (!direct)
                    result_reg <= alu_res;
                else
                    result_reg <= writeData;
            end

            // Assert done as a one-cycle pulse when we move into HALT
            if ((current_state == EXECUTE) && (next_state == HALT) && (writeEnable == 1'b0)) begin
                // No write-back expected, operation finished -> pulse done
                done_reg <= 1'b1;
            end
            // If we go from WRITE_BACK -> HALT, also pulse done (operation finished and written)
            else if ((current_state == WRITE_BACK) && (next_state == HALT)) begin
                done_reg <= 1'b1;
            end
        end
    end

    // Combinational next-state logic and control signals
    always @(*) begin
        next_state = current_state;
        regWrite = 1'b0;
        operandZ = 32'd0;

        // result is driven from registered value for external view
        // but we still update the output 'result' from result_reg (registered)
        // done is driven from done_reg
        // Set operandZ according to instruction type (I-type vs R-type)
        if (ALUopcode[5]) begin
            // sign-extend 16->32 (imm[15] is sign bit)
            operandZ = {{16{imm[15]}}, imm};
        end else begin
            operandZ = registerZ_out;
        end

        case (current_state)
            IDLE: begin
                if (execute_pulse) next_state = EXECUTE;
            end

            EXECUTE: begin
                if (writeEnable) begin
                    next_state = WRITE_BACK;
                end else begin
                    next_state = HALT;
                end
            end

            WRITE_BACK: begin
                // Turn on regWrite only while in combinational view of WRITE_BACK
                regWrite = 1'b1;
                // after this combinational evaluation, sequential block will move to HALT
                next_state = HALT;
            end

            HALT: begin
                // Wait here until controller deasserts execute_pulse and the control unit samples done
                // next_state transition back to IDLE is controlled in sequential logic by execute_pulse (but we stay combinationally)
                if (!execute_pulse) next_state = IDLE;
                else next_state = HALT;
            end

            default: next_state = IDLE;
        endcase
    end

    // Drive outputs from the registered values for stable timing
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            result <= 32'd0;
            done   <= 1'b0;
        end else begin
            result <= result_reg;
            done   <= done_reg;
        end
    end

endmodule
