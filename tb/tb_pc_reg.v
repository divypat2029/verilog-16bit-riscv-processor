
`timescale 1ns/1ps
module tb_pc_reg;
    reg         clk, rst, en;
    reg  [15:0] next_pc;
    wire [15:0] pc;

    pc_reg dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .next_pc(next_pc),
        .pc(pc)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        rst = 1'b1; en = 1'b1; next_pc = 16'h0002;
        #12;

        @(negedge clk);
        rst = 1'b0; en = 1'b1; next_pc = 16'h0002; // pc -> 0002
        @(posedge clk); #1;

        @(negedge clk);
        next_pc = 16'h0004;                       // pc -> 0004
        @(posedge clk); #1;

        @(negedge clk);
        en = 1'b0; next_pc = 16'h0006;            // stall: pc stays 0004
        @(posedge clk); #1;

        @(negedge clk);
        en = 1'b1; next_pc = 16'h0010;            // jump/branch target -> 0010
        @(posedge clk); #1;

        @(negedge clk);
        rst = 1'b1;                               // synchronous reset -> 0000
        @(posedge clk); #1;

        $stop;
    end
endmodule