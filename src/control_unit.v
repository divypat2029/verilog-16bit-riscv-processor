
module control_unit (
    input  [3:0] opcode,
    output reg   reg_write,
    output reg   mem_read,
    output reg   mem_write,
    output reg   alu_src,
    output reg   mem_to_reg,
    output reg   branch,
    output reg [2:0] alu_ctrl
);
    always @(*) begin
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        alu_ctrl   = 3'b000;

        case (opcode)
            4'h0: begin // NOP
            end
            4'h1: begin // ADD R-type
                reg_write = 1'b1;
                alu_ctrl  = 3'b000;
            end
            4'h2: begin // SUB R-type
                reg_write = 1'b1;
                alu_ctrl  = 3'b001;
            end
            4'h3: begin // AND R-type
                reg_write = 1'b1;
                alu_ctrl  = 3'b010;
            end
            4'h4: begin // OR R-type
                reg_write = 1'b1;
                alu_ctrl  = 3'b011;
            end
            4'h5: begin // XOR R-type
                reg_write = 1'b1;
                alu_ctrl  = 3'b100;
            end
            4'h6: begin // ADDI (immediate)
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_ctrl  = 3'b000;
            end
            4'h7: begin // LOAD
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                alu_ctrl   = 3'b000;
            end
            4'h8: begin // STORE
                mem_write = 1'b1;
                alu_src   = 1'b1;
                alu_ctrl  = 3'b000;
            end
            4'h9: begin // BEQ (branch)
                branch   = 1'b1;
                alu_ctrl = 3'b001;
            end
            default: begin
            end
        endcase
    end
endmodule