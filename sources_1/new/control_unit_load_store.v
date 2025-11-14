`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 14.10.2025 14:35:55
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
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module control_unit_load_store (
    input  wire        clk,
    input  wire        reset,
    input  wire        execute_pulse,
    input  wire        is_load_op,
    output reg         reg_write_enable,
    output reg         mem_write_enable,
    output reg         mem_read_enable,
    output wire        direct,
    input  wire        first,
    input  wire        second,
    input  wire        third,
    output reg         done
);

    parameter IDLE         = 3'b000;
    parameter MEM_READ     = 3'b001;
    parameter WRITE_BACK   = 3'b010;
    parameter MEM_WRITE    = 3'b011;
    parameter WAIT_RELEASE = 3'b100;

    reg [2:0] current_state, next_state;
    
    // The 'direct' signal is now driven directly by the instruction type.
    // This is a combinational assignment.
    assign direct = is_load_op;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            done <= 1'b0;
            current_state <= IDLE;
        end else begin
            current_state <= next_state;
            done <= 1'b0;
            if(current_state == WAIT_RELEASE) done <= 1'b1;
        end
    end

    always @(*) begin
        next_state       = current_state;
        reg_write_enable = 1'b0;
        mem_write_enable = 1'b0;
        mem_read_enable = 1'b0;

        case (current_state)
            IDLE: begin
                if (execute_pulse) begin
                    if (is_load_op) begin
                        next_state = MEM_READ;
                    end else begin
                        // For a non-load op like a store, we go to MEM_WRITE.
                        // For an ALU op, you would add another path here.
                        next_state = MEM_WRITE;
                    end
                end
            end
            MEM_READ: begin
                if(first) begin
                    mem_read_enable = 1'b1;
                    next_state = WRITE_BACK;
                end
                else next_state = MEM_READ;
            end
            WRITE_BACK: begin
                reg_write_enable = 1'b1;
                if(third) begin
                    // Note that 'direct' will be high here only if 'is_load_op' is high.
                    // This is the desired behavior.
                    next_state       = WAIT_RELEASE;
                end
                else next_state = WRITE_BACK;
            end
            MEM_WRITE: begin
                if(first && second) begin
                    mem_write_enable = 1'b1;
                    next_state = WAIT_RELEASE;
                end
                else next_state = MEM_WRITE;
            end
            WAIT_RELEASE: begin
                if(!execute_pulse) begin
                    next_state = IDLE;
                end
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end

endmodule
