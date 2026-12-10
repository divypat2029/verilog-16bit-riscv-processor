module pc_reg (
    input         clk,
    input         rst,
    input         en,
    input  [15:0] next_pc,
    output reg [15:0] pc
);
    always @(posedge clk) begin
        if (rst) begin
            pc <= 16'h0000;
        end else if (en) begin
            pc <= next_pc;
        end
    end
endmodule
