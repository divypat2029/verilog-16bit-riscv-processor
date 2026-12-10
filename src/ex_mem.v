module ex_mem (
    input             clk,
    input             rst,
    input             en,
    input             flush,
    input             reg_write_in,
    input             mem_read_in,
    input             mem_write_in,
    input             mem_to_reg_in,
    input      [15:0] alu_result_in,
    input             zero_in,
    input      [15:0] branch_target_in,
    input      [15:0] write_data_in,
    input      [2:0]  rd_in,
    output reg        reg_write_out,
    output reg        mem_read_out,
    output reg        mem_write_out,
    output reg        mem_to_reg_out,
    output reg [15:0] alu_result_out,
    output reg        zero_out,
    output reg [15:0] branch_target_out,
    output reg [15:0] write_data_out,
    output reg [2:0]  rd_out
);
    always @(posedge clk) begin
        if (rst || flush) begin
            reg_write_out     <= 1'b0;
            mem_read_out      <= 1'b0;
            mem_write_out     <= 1'b0;
            mem_to_reg_out    <= 1'b0;
            alu_result_out    <= 16'h0000;
            zero_out          <= 1'b0;
            branch_target_out <= 16'h0000;
            write_data_out    <= 16'h0000;
            rd_out            <= 3'd0;
        end else if (en) begin
            reg_write_out     <= reg_write_in;
            mem_read_out      <= mem_read_in;
            mem_write_out     <= mem_write_in;
            mem_to_reg_out    <= mem_to_reg_in;
            alu_result_out    <= alu_result_in;
            zero_out          <= zero_in;
            branch_target_out <= branch_target_in;
            write_data_out    <= write_data_in;
            rd_out            <= rd_in;
        end
    end
endmodule
