module if_id (
    input             clk,
    input             rst,
    input             en,
    input             flush,
    input      [15:0] pc_next_in,
    input      [15:0] instr_in,
    output reg [15:0] pc_next_out,
    output reg [15:0] instr_out
);
    always @(posedge clk) begin
        if (rst || flush) begin
            pc_next_out <= 16'h0000;
            instr_out   <= 16'h0000; // NOP
        end else if (en) begin
            pc_next_out <= pc_next_in;
            instr_out   <= instr_in;
        end
    end
endmodule
