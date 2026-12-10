module riscv_16_core (
    input         clk,
    input         rst,
    output [15:0] pc_out,
    output [15:0] alu_result_out,
    output [15:0] wb_data_out
);
    // IF stage wires
    wire [15:0] pc_current, pc_plus_1, pc_next, instr_if;
    wire        branch_taken;
    wire [15:0] branch_target;

    // IF/ID pipeline wires
    wire [15:0] pc_next_id, instr_id;
    wire        pc_en, if_id_en, if_id_flush, id_ex_flush;

    // Decode & control wires
    wire [3:0]  opcode_id = instr_id[15:12];
    wire [2:0]  rd_id     = instr_id[11:9];
    wire [2:0]  rs1_id    = instr_id[8:6];
    wire [2:0]  rs2_id    = instr_id[5:3];
    wire [15:0] imm_id    = {{10{instr_id[5]}}, instr_id[5:0]};

    wire        reg_write_id, mem_read_id, mem_write_id, alu_src_id, mem_to_reg_id, branch_id;
    wire [2:0]  alu_ctrl_id;
    wire [15:0] rdata1_id, rdata2_id;

    // ID/EX pipeline wires
    wire        reg_write_ex, mem_read_ex, mem_write_ex, alu_src_ex, mem_to_reg_ex, branch_ex;
    wire [2:0]  alu_ctrl_ex;
    wire [15:0] pc_next_ex, rdata1_ex, rdata2_ex, imm_ex;
    wire [2:0]  rs1_ex, rs2_ex, rd_ex;

    // Forwarding & EX wires
    wire [1:0]  forward_a, forward_b;
    wire [15:0] alu_in_a, alu_in_b_raw, alu_in_b, alu_result_ex, branch_target_ex;
    wire        zero_ex;

    // EX/MEM pipeline wires
    wire        reg_write_mem, mem_read_mem, mem_write_mem, mem_to_reg_mem, zero_mem;
    wire [15:0] alu_result_mem, branch_target_mem, write_data_mem;
    wire [2:0]  rd_mem;

    // MEM & MEM/WB wires
    wire [15:0] mem_rdata_mem;
    wire        reg_write_wb, mem_to_reg_wb;
    wire [15:0] mem_data_wb, alu_result_wb, wb_data;
    wire [2:0]  rd_wb;

    // Branch decision & next PC
    assign branch_taken     = branch_ex && zero_ex;
    assign branch_target_ex = pc_next_ex + imm_ex;
    assign pc_plus_1        = pc_current + 16'd1;
    assign pc_next          = branch_taken ? branch_target_ex : pc_plus_1;

    pc_reg u_pc (
        .clk(clk),
        .rst(rst),
        .en(pc_en),
        .next_pc(pc_next),
        .pc(pc_current)
    );

    imem u_imem (
        .addr(pc_current),
        .instr(instr_if)
    );

    if_id u_if_id (
        .clk(clk),
        .rst(rst),
        .en(if_id_en),
        .flush(if_id_flush),
        .pc_next_in(pc_plus_1),
        .instr_in(instr_if),
        .pc_next_out(pc_next_id),
        .instr_out(instr_id)
    );

    control_unit u_ctrl (
        .opcode(opcode_id),
        .reg_write(reg_write_id),
        .mem_read(mem_read_id),
        .mem_write(mem_write_id),
        .alu_src(alu_src_id),
        .mem_to_reg(mem_to_reg_id),
        .branch(branch_id),
        .alu_ctrl(alu_ctrl_id)
    );

    reg_file u_rf (
        .clk(clk),
        .we(reg_write_wb),
        .raddr1(rs1_id),
        .raddr2(rs2_id),
        .waddr(rd_wb),
        .wdata(wb_data),
        .rdata1(rdata1_id),
        .rdata2(rdata2_id)
    );

    id_ex u_id_ex (
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .flush(id_ex_flush),
        .reg_write_in(reg_write_id),
        .mem_read_in(mem_read_id),
        .mem_write_in(mem_write_id),
        .alu_src_in(alu_src_id),
        .mem_to_reg_in(mem_to_reg_id),
        .branch_in(branch_id),
        .alu_ctrl_in(alu_ctrl_id),
        .pc_next_in(pc_next_id),
        .rdata1_in(rdata1_id),
        .rdata2_in(rdata2_id),
        .imm_in(imm_id),
        .rs1_in(rs1_id),
        .rs2_in(rs2_id),
        .rd_in(rd_id),
        .reg_write_out(reg_write_ex),
        .mem_read_out(mem_read_ex),
        .mem_write_out(mem_write_ex),
        .alu_src_out(alu_src_ex),
        .mem_to_reg_out(mem_to_reg_ex),
        .branch_out(branch_ex),
        .alu_ctrl_out(alu_ctrl_ex),
        .pc_next_out(pc_next_ex),
        .rdata1_out(rdata1_ex),
        .rdata2_out(rdata2_ex),
        .imm_out(imm_ex),
        .rs1_out(rs1_ex),
        .rs2_out(rs2_ex),
        .rd_out(rd_ex)
    );

    forwarding_unit u_fwd (
        .ex_mem_reg_write(reg_write_mem),
        .ex_mem_rd(rd_mem),
        .mem_wb_reg_write(reg_write_wb),
        .mem_wb_rd(rd_wb),
        .id_ex_rs1(rs1_ex),
        .id_ex_rs2(rs2_ex),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    assign alu_in_a = (forward_a == 2'b10) ? alu_result_mem :
                      (forward_a == 2'b01) ? wb_data        : rdata1_ex;

    assign alu_in_b_raw = (forward_b == 2'b10) ? alu_result_mem :
                          (forward_b == 2'b01) ? wb_data        : rdata2_ex;

    assign alu_in_b = alu_src_ex ? imm_ex : alu_in_b_raw;

    alu_16 u_alu (
        .a(alu_in_a),
        .b(alu_in_b),
        .alu_ctrl(alu_ctrl_ex),
        .result(alu_result_ex),
        .zero(zero_ex)
    );

    ex_mem u_ex_mem (
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .flush(1'b0),
        .reg_write_in(reg_write_ex),
        .mem_read_in(mem_read_ex),
        .mem_write_in(mem_write_ex),
        .mem_to_reg_in(mem_to_reg_ex),
        .alu_result_in(alu_result_ex),
        .zero_in(zero_ex),
        .branch_target_in(branch_target_ex),
        .write_data_in(alu_in_b_raw),
        .rd_in(rd_ex),
        .reg_write_out(reg_write_mem),
        .mem_read_out(mem_read_mem),
        .mem_write_out(mem_write_mem),
        .mem_to_reg_out(mem_to_reg_mem),
        .alu_result_out(alu_result_mem),
        .zero_out(zero_mem),
        .branch_target_out(branch_target_mem),
        .write_data_out(write_data_mem),
        .rd_out(rd_mem)
    );

    dmem u_dmem (
        .clk(clk),
        .mem_read(mem_read_mem),
        .mem_write(mem_write_mem),
        .addr(alu_result_mem),
        .wdata(write_data_mem),
        .rdata(mem_rdata_mem)
    );

    mem_wb u_mem_wb (
        .clk(clk),
        .rst(rst),
        .en(1'b1),
        .flush(1'b0),
        .reg_write_in(reg_write_mem),
        .mem_to_reg_in(mem_to_reg_mem),
        .mem_data_in(mem_rdata_mem),
        .alu_result_in(alu_result_mem),
        .rd_in(rd_mem),
        .reg_write_out(reg_write_wb),
        .mem_to_reg_out(mem_to_reg_wb),
        .mem_data_out(mem_data_wb),
        .alu_result_out(alu_result_wb),
        .rd_out(rd_wb)
    );

    assign wb_data = mem_to_reg_wb ? mem_data_wb : alu_result_wb;

    hazard_unit u_haz (
        .id_ex_mem_read(mem_read_ex),
        .id_ex_rd(rd_ex),
        .if_id_rs1(rs1_id),
        .if_id_rs2(rs2_id),
        .branch_taken(branch_taken),
        .pc_en(pc_en),
        .if_id_en(if_id_en),
        .if_id_flush(if_id_flush),
        .id_ex_flush(id_ex_flush)
    );

    assign pc_out         = pc_current;
    assign alu_result_out = alu_result_ex;
    assign wb_data_out    = wb_data;
endmodule
