`timescale 1ns/1ps
module tb_control_unit;
    reg  [3:0] opcode;
    wire       reg_write;
    wire       mem_read;
    wire       mem_write;
    wire       alu_src;
    wire       mem_to_reg;
    wire       branch;
    wire [2:0] alu_ctrl;

    control_unit dut (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .alu_src(alu_src),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .alu_ctrl(alu_ctrl)
    );

    initial begin
        opcode = 4'h0; #10; // NOP
        opcode = 4'h1; #10; // ADD: reg_write=1, alu_ctrl=3'b000
        opcode = 4'h2; #10; // SUB: reg_write=1, alu_ctrl=3'b001
        opcode = 4'h3; #10; // AND: reg_write=1, alu_ctrl=3'b010
        opcode = 4'h4; #10; // OR:  reg_write=1, alu_ctrl=3'b011
        opcode = 4'h5; #10; // XOR: reg_write=1, alu_ctrl=3'b100
        opcode = 4'h6; #10; // ADDI: reg_write=1, alu_src=1, alu_ctrl=3'b000
        opcode = 4'h7; #10; // LOAD: reg_write=1, mem_read=1, alu_src=1, mem_to_reg=1, alu_ctrl=3'b000
        opcode = 4'h8; #10; // STORE: mem_write=1, alu_src=1, alu_ctrl=3'b000
        opcode = 4'h9; #10; // BEQ: branch=1, alu_ctrl=3'b001
        opcode = 4'hF; #10; // Default / unmapped opcode
        $stop;
    end
endmodule
