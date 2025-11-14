`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.10.2025 15:18:30
// Design Name: 
// Module Name: load_store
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


module load_store (
    input  wire        clk,
    input  wire        btn_reset,
    input  wire        btn_execute,
    input  wire [5:0] opcode,
    input wire [15:0] offset,
    input wire [4:0] rs1,
    input wire [4:0] rs2,
    output wire [31:0] out,
    output wire done
);

    // Decode instruction and operands from switches
    wire        is_store_op    = opcode[1];
    wire        is_load_op     = opcode[0];
    wire [4:0]  rd_rs_addr     = rs1; // Destination (for LD) or Source (for ST)
    wire [4:0]  rb_addr        = rs2;   // Base register for address calculation
    wire [15:0] signed_offset  = offset; // Sign-extended offset

    // Internal datapath wires
    wire [31:0] display_reg_data;
    wire [31:0] mem_read_data;
    wire [31:0] effective_address;
    wire [31:0] reg_rs_data_out; // Data read from the source register for storing
    
    // Control signals
    wire        reg_write_enable;
    wire        mem_write_enable;
    wire        mem_read_enable;
    wire        direct_ctrl; // Unified control signal wire
    wire        first, second, third;

    // Synchronizer and edge detector for the execute button
//    reg [1:0] execute_sync;
//    always @(posedge clk) begin
//        execute_sync <= {execute_sync[0], btn_execute};
//    end
//    wire execute_pulse = ~execute_sync[1] & execute_sync[0];

    // INSTANCE 1: Address Calculation (effective_address = Reg[rb_addr] + offset)
    top_module_rb rb_addr_calc (
        .clk(clk),
        .reset(btn_reset),
        .execute_pulse(btn_execute),
        .writeEnable(1'b0),          // Never writes to register file
        .registerAddrX(5'h0),
        .registerAddrY(rb_addr),     // Reads the base register
        .registerAddrZ(5'h0),        // Unused
        .imm(signed_offset),
        .ALUopcode(6'b110000),      
        .writeData(32'h0),
        .direct(1'b0),
        .result(effective_address),
        .done(first)
    );

    // INSTANCE 2: Read Source Register for STORE operation (reg_rs_data_out = Reg[rd_rs_addr])
    top_module_rb rb_store_data_read (
        .clk(clk),
        .reset(btn_reset),
        .execute_pulse(btn_execute && (!is_load_op)),
        .writeEnable(1'b0),          // Never writes
        .registerAddrX(5'h0),
        .registerAddrY(rd_rs_addr),  // Reads the source register value
        .registerAddrZ(5'h0),        // Unused
        .imm(16'h0),
        .ALUopcode(6'b110000),      // Configured to perform Reg[Y] + 0
        .writeData(32'h0),
        .direct(1'b0),
        .result(reg_rs_data_out),
        .done(second)
    );

    // INSTANCE 3: Write-Back for LOAD operation (Reg[rd_rs_addr] <= mem_read_data)
    top_module_rb rb_load_writeback (
        .clk(clk),
        .reset(btn_reset),
        .execute_pulse(btn_execute  && reg_write_enable),
        .writeEnable(reg_write_enable), // Controlled by CU
        .registerAddrX(rd_rs_addr),     // Writes to destination register
        .registerAddrY(5'h0),           // Not used for reading
        .registerAddrZ(5'h0),           // Not used for reading
        .imm(16'h0),
        .ALUopcode(6'b000000),         // ALU operation is irrelevant when direct=1
        .writeData(mem_read_data),     // Data comes from memory
        .direct(direct_ctrl),          // Selects memory data path for LOAD
        .result(display_reg_data),
        .done(third)      // Output to LEDs
    );

    // Data Memory instance
    memory mem (
        .clk(clk),
        .writeEnable(mem_write_enable),
        .Addr(effective_address),
        .readEnable(mem_read_enable),
        .memWriteVal(reg_rs_data_out), // Use data from the dedicated read instance
        .out(mem_read_data)
    );

//    ram_memory ram(
//        .clk(clk),
//        .btnu(1'b0),
//        .memRead(mem_read_enable),
//        .memWrite(mem_write_enable),
//        .addr(effective_address),
//        .writeData(reg_rs_data_out),
//        .readData(mem_read_data)
//    );

    // Control Unit instance
    control_unit_load_store cu (
        .clk(clk),
        .reset(btn_reset),
        .execute_pulse(btn_execute),
        .is_load_op(is_load_op),
        .reg_write_enable(reg_write_enable),
        .mem_write_enable(mem_write_enable),
        .mem_read_enable(mem_read_enable),
        .direct(direct_ctrl),
        .first(first),
        .second(second),
        .third(third),
        .done(done)
    );

    assign out = is_load_op ? mem_read_data : reg_rs_data_out;

    // Drive LEDs based on display select switch
//    assign out = display_select ? out1[31:16] : out1[15:0];
    
endmodule
