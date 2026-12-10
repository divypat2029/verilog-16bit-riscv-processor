
module id_ex (
    input             clk,
    input             rst,
    input             en,
    input             flush,
    input             reg_write_in,
    input             mem_read_in,
    input             mem_write_in,
    input             alu_src_in,
    input             mem_to_reg_in,
    input             branch_in,
    input      [2:0]  alu_ctrl_in,
    input      [15:0] pc_next_in,
    input      [15:0] rdata1_in,
    input      [15:0] rdata2_in,
    input      [15:0] imm_in,
    input      [2:0]  rs1_in,
    input      [2:0]  rs2_in,
    input      [2:0]  rd_in,
    output reg        reg_write_out,
    output reg        mem_read_out,
    output reg        mem_write_out,
    output reg        alu_src_out,
    output reg        mem_to_reg_out,
    output reg        branch_out,
    output reg [2:0]  alu_ctrl_out,
    output reg [15:0] pc_next_out,
    output reg [15:0] rdata1_out,
    output reg [15:0] rdata2_out,
    output reg [15:0] imm_out,
    output reg [2:0]  rs1_out,
    output reg [2:0]  rs2_out,
    output reg [2:0]  rd_out
);
    always @(posedge clk) begin
        if (rst || flush) begin
            reg_write_out  <= 1'b0;
            mem_read_out   <= 1'b0;
            mem_write_out  <= 1'b0;
            alu_src_out    <= 1'b0;
            mem_to_reg_out <= 1'b0;
            branch_out     <= 1'b0;
            alu_ctrl_out   <= 3'b000;
            pc_next_out    <= 16'h0000;
            rdata1_out     <= 16'h0000;
            rdata2_out     <= 16'h0000;
            imm_out        <= 16'h0000;
            rs1_out        <= 3'd0;
            rs2_out        <= 3'd0;
            rd_out         <= 3'd0;
        end else if (en) begin
            reg_write_out  <= reg_write_in;
            mem_read_out   <= mem_read_in;
            mem_write_out  <= mem_write_in;
            alu_src_out    <= alu_src_in;
            mem_to_reg_out <= mem_to_reg_in;
            branch_out     <= branch_in;
            alu_ctrl_out   <= alu_ctrl_in;
            pc_next_out    <= pc_next_in;
            rdata1_out     <= rdata1_in;
            rdata2_out     <= rdata2_in;
            imm_out        <= imm_in;
            rs1_out        <= rs1_in;
            rs2_out        <= rs2_in;
            rd_out         <= rd_in;
        end
    end
endmodule