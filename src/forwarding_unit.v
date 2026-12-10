
module forwarding_unit (
    input            ex_mem_reg_write,
    input      [2:0] ex_mem_rd,
    input            mem_wb_reg_write,
    input      [2:0] mem_wb_rd,
    input      [2:0] id_ex_rs1,
    input      [2:0] id_ex_rs2,
    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);
    always @(*) begin
        // Default: use register file output in EX
        forward_a = 2'b00;
        forward_b = 2'b00;

        // Forward A (rs1)
        if (ex_mem_reg_write && (ex_mem_rd != 3'd0) && (ex_mem_rd == id_ex_rs1)) begin
            forward_a = 2'b10; // From EX/MEM
        end else if (mem_wb_reg_write && (mem_wb_rd != 3'd0) && (mem_wb_rd == id_ex_rs1)) begin
            forward_a = 2'b01; // From MEM/WB
        end

        // Forward B (rs2)
        if (ex_mem_reg_write && (ex_mem_rd != 3'd0) && (ex_mem_rd == id_ex_rs2)) begin
            forward_b = 2'b10; // From EX/MEM
        end else if (mem_wb_reg_write && (mem_wb_rd != 3'd0) && (mem_wb_rd == id_ex_rs2)) begin
            forward_b = 2'b01; // From MEM/WB
        end
    end
endmodule