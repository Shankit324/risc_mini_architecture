`timescale 1ns / 1ps

module reg_transfer (
    input wire clk,
    input wire reset,
    input wire execute_pulse,
    input wire flag, 
    input wire [4:0] regAddrX,
    input wire [4:0] regAddrY,
    input wire [4:0] regAddrZ,
    output reg [31:0] out,
    output reg done
);
    parameter IDLE      = 2'b00;
    parameter COMPARE   = 2'b01;
    parameter STORE     = 2'b10;
    parameter HALT      = 2'b11;

    wire compare_done, rb_done;
    wire [31:0] compare_out, ans;
    reg [4:0] addr;
    reg  [1:0]  current_state, next_state;

    // Registered versions for stable write & done pulse
    reg [31:0]  result_reg;
    reg         done_reg;
    reg         write_enable_rb;

    // Register bank instance 1 (Main ALU)
    // --- FIXED: Wiring based on custom format ---
    top_module_rb tm_rb (
        .clk(clk),
        .reset(reset),
        .writeEnable(write_enable_rb), // Controlled by decoder
        .direct(1'b0),
        .imm(16'b0), // Immediate value for I-types
        .ALUopcode(6'b110001), // 6-bit control code from decoder
        .registerAddrX(regAddrX), // Destination (set by decoder)
        .registerAddrY(addr), // Source 1
        .registerAddrZ(5'b0), // Source 2 (for R-Type)
        .writeData(32'h0),
        .execute_pulse(write_enable_rb),
        .result(ans),
        .done(rb_done)
    );

    // Register bank instance 2 (compare for compare)
    top_module_rb tmrb2(
        .clk(clk),
        .reset(reset),
        .writeEnable(1'b0), // Compare op doesn't write back
        .direct(1'b0),
        .imm(16'b0),
        .ALUopcode(6'b010001), // R-type SUB (fn=10, sel=001, type=0)
        .registerAddrX(5'b0), // No destination
        .registerAddrY(regAddrY), // Source 1 (rs)
        .registerAddrZ(regAddrZ), // Source 2 (rt)
        .writeData(32'b0),
        .execute_pulse(flag),
        .result(compare_out),
        .done(compare_done)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state <= IDLE;
            result_reg    <= ans;
            done_reg      <= 1'b0;
        end else begin
            current_state <= next_state;
            // Assert done as a one-cycle pulse when we move into HALT
            if ((current_state == STORE) && (next_state == HALT) && (write_enable_rb == 1'b0)) begin
                // No write-back expected, operation finished -> pulse done
                done_reg <= 1'b1;
            end
            // If we go from WRITE_BACK -> HALT, also pulse done (operation finished and written)
            else if ((current_state == COMPARE) && (next_state == HALT)) begin
                done_reg <= 1'b1;
            end
        end
    end

    always @(*) begin
        next_state = current_state;
        write_enable_rb = 1'b0;
        addr = 5'b0;

        case (current_state)
            IDLE: begin
                if (execute_pulse) begin
                    if(flag) begin
                        next_state = COMPARE;
                    end
                    else begin
                        addr = regAddrY;
                        write_enable_rb = 1'b1;
                        next_state = STORE;
                    end
                end
            end

            COMPARE: begin
                if(!compare_done) next_state = COMPARE;
                else begin
                    if(compare_out != 32'h00000000 && compare_out[31] == 1'b0) addr = regAddrY;
                    else addr = regAddrZ;
                    next_state = STORE;
                end
            end

            STORE: begin
                write_enable_rb = 1'b1;
                if(!compare_done) next_state = STORE;
                else next_state = HALT;
            end

            HALT: begin
                if (!execute_pulse) next_state = IDLE;
                else next_state = HALT;
            end

            default: next_state = IDLE;
        endcase
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            out <= 32'd0;
            done   <= 1'b0;
        end else begin
            out <= result_reg;
            done   <= done_reg;
        end
    end

endmodule