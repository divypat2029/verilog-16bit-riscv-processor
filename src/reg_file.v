module reg_file (
    input         clk,
    input         we,
    input  [2:0]  raddr1,
    input  [2:0]  raddr2,
    input  [2:0]  waddr,
    input  [15:0] wdata,
    output [15:0] rdata1,
    output [15:0] rdata2
);
    reg [15:0] regs [0:7];
    integer i;

    initial begin
        for (i = 0; i < 8; i = i + 1) begin
            regs[i] = 16'h0000;
        end
    end

    always @(posedge clk) begin
        if (we && (waddr != 3'b000)) begin
            regs[waddr] <= wdata;
        end
    end

    assign rdata1 = (raddr1 == 3'b000) ? 16'h0000 : regs[raddr1];
    assign rdata2 = (raddr2 == 3'b000) ? 16'h0000 : regs[raddr2];
endmodule
