module hazard_unit (
    input       id_ex_mem_read,
    input [2:0] id_ex_rd,
    input [2:0] if_id_rs1,
    input [2:0] if_id_rs2,
    input       branch_taken,
    output reg  pc_en,
    output reg  if_id_en,
    output reg  if_id_flush,
    output reg  id_ex_flush
);
    wire load_use_hazard;

    assign load_use_hazard = id_ex_mem_read &&
                             (id_ex_rd != 3'd0) &&
                             ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2));

    always @(*) begin
        pc_en       = 1'b1;
        if_id_en    = 1'b1;
        if_id_flush = 1'b0;
        id_ex_flush = 1'b0;

        if (load_use_hazard) begin
            pc_en       = 1'b0; // Hold PC
            if_id_en    = 1'b0; // Hold IF/ID
            id_ex_flush = 1'b1; // Insert bubble into EX
        end

        if (branch_taken) begin
            if_id_flush = 1'b1; // Flush wrong-path instruction in IF/ID
            id_ex_flush = 1'b1; // Flush wrong-path instruction in ID/EX
        end
    end
endmodule
