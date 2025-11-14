`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03.09.2025 14:45:25
// Design Name: 
// Module Name: alu_wrapper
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


module alu_wrapper(
    input wire [31:0]a,
    input wire [31:0]b,
    input wire [2:0]sel,
    input wire [1:0]fn,
    output reg [31:0]out
    );
    
    wire [31:0]and_, or_, xor_, nor_, sub_, shift_, ham_, add_, decrement_, increment_;
    wire cout;
    
    and_32bit out1(a, b, and_);
    or_32bit out2(a, b, or_);
    xor_32bit out3(a, b, xor_);
    nor_32bit out4(a, b, nor_);
    add_sub_32bit out5(a, b, 1'b1, sub_, cout);
    add_sub_32bit out8(a, b, 1'b0, add_, cout);
    add_sub_32bit out11(a, 32'h00000004, 1'b1, decrement_, cout);
    add_sub_32bit out12(a, 32'h00000004, 1'b0, increment_, cout);
    ham_32bit out6(a, ham_);
    shift_32bit sf(a, b[4:0], sel[1], sel[0], shift_);
    
always @(*) begin
    if (fn == 2'b00) begin // lui
        if (sel == 3'b000) begin
            out[31:16] = b[31:16];
            out[15:0] = 16'h0000;
        end else if (sel == 3'b100) begin // not
            out = ~a; 
        end
        else if(sel == 3'b001) begin // ham
            out = ham_;
        end
    end else if (fn == 2'b01) begin // slt
        if (sel == 3'b000) begin
        if ((a[31] != b[31]) && (a[31] == 1)) begin
            out = 32'h00000001;
        end 
        else if ((a[31] != b[31]) && (a[31] == 0)) begin
            out = 32'h00000000;
        end 
        else begin
            if (sub_[31] == 1'b1) begin
                out = 32'h00000001;
            end else begin
                out = 32'h00000000;
            end
        end
        end 
        else begin
        if ((a[31] != b[31]) && (a[31] == 1)) begin
            out = 32'h00000000;
        end 
        else if ((a[31] != b[31]) && (a[31] == 0)) begin
            out = 32'h00000001;
        end 
        else begin
            if (sub_[31] == 1'b0) begin
                out = 32'h00000001;
            end 
            else begin
                out = 32'h00000000;
            end
        end
        end
    end else if (fn == 2'b10) begin // arithmetic
        if (sel == 3'b000) out = add_;
        else if (sel == 3'b001) out = sub_;
        else if (sel == 3'b010) out = decrement_;
        else out = increment_;
        if ((sel == 3'b000 && (a[31] == b[31]) && (add_[31] != a[31])) ||
            (sel == 3'b001 && (a[31] != b[31]) && (sub_[31] != a[31])) || 
            (sel == 3'b011 && (a[31] == b[31]) && (increment_[31] != a[31])) ||
            (sel == 3'b010 && (a[31] != b[31]) && (decrement_[31] != a[31]))) begin
            out[31] = 1'b1;
        end
    end else if (fn == 2'b11) begin // logic
        if (sel == 3'b000) begin
            out = and_;
        end 
        else if (sel == 3'b001) begin
            out = or_;
        end 
        else if (sel == 3'b010) begin
            out = xor_;
        end 
        else if (sel == 3'b011) begin
            out = nor_;

        end 
        else begin
            out = shift_;
        end
    end
end

endmodule
