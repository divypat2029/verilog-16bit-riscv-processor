`timescale 1ns/1ps
module tb_reg_file;
    reg         clk;
    reg         we;
    reg  [2:0]  raddr1, raddr2, waddr;
    reg  [15:0] wdata;
    wire [15:0] rdata1, rdata2;

    reg_file dut (
        .clk(clk),
        .we(we),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        we = 1'b0; waddr = 3'd0; wdata = 16'h0000;
        raddr1 = 3'd0; raddr2 = 3'd1;
        #10;

        @(negedge clk);
        we = 1'b1; waddr = 3'd0; wdata = 16'hAAAA;
        @(posedge clk); #1;

        @(negedge clk);
        we = 1'b1; waddr = 3'd1; wdata = 16'h0015;
        @(posedge clk); #1;

        @(negedge clk);
        we = 1'b1; waddr = 3'd2; wdata = 16'h002A;
        @(posedge clk); #1;

        @(negedge clk);
        we = 1'b0; waddr = 3'd1; wdata = 16'hFFFF;
        @(posedge clk); #1;

        raddr1 = 3'd1; raddr2 = 3'd2; #10;
        raddr1 = 3'd0; raddr2 = 3'd1; #10;

        $stop;
    end
endmodule
  
