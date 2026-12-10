`timescale 1ns/1ps
module tb_riscv_16_core;
    reg         clk;
    reg         rst;
    wire [15:0] pc_out;
    wire [15:0] alu_result_out;
    wire [15:0] wb_data_out;

    riscv_16_core dut (
        .clk(clk),
        .rst(rst),
        .pc_out(pc_out),
        .alu_result_out(alu_result_out),
        .wb_data_out(wb_data_out)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        // Load test program into instruction memory
        // Format: [15:12]=opcode, [11:9]=rd, [8:6]=rs1, [5:0]=rs2/imm
        // ADDI R1, R0, #5   -> op=4'h6, rd=3'd1, rs1=3'd0, imm=6'd5
        dut.u_imem.rom[0] = {4'h6, 3'd1, 3'd0, 6'd5};
        // ADDI R2, R0, #7   -> op=4'h6, rd=3'd2, rs1=3'd0, imm=6'd7
        dut.u_imem.rom[1] = {4'h6, 3'd2, 3'd0, 6'd7};
        // ADD  R3, R1, R2   -> op=4'h1, rd=3'd3, rs1=3'd1, rs2=3'd2, 3'd0
        dut.u_imem.rom[2] = {4'h1, 3'd3, 3'd1, 3'd2, 3'd0};
        // STORE R3, R0, #2  -> op=4'h8, rd=3'd0, rs1=3'd0, imm=6'd2 (data from rs2 mux)
        dut.u_imem.rom[3] = {4'h8, 3'd0, 3'd0, 6'd2};
        // LOAD R4, R0, #2   -> op=4'h7, rd=3'd4, rs1=3'd0, imm=6'd2
        dut.u_imem.rom[4] = {4'h7, 3'd4, 3'd0, 6'd2};
        // ADD  R5, R4, R1   -> load-use hazard on R4
        dut.u_imem.rom[5] = {4'h1, 3'd5, 3'd4, 3'd1, 3'd0};
        // NOP
        dut.u_imem.rom[6] = 16'h0000;

        rst = 1'b1;
        #12;
        @(negedge clk);
        rst = 1'b0;

        #140;
        $stop;
    end
endmodule
