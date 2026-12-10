`timescale 1ns/1ps
module tb_dmem;
    reg         clk;
    reg         mem_read;
    reg         mem_write;
    reg  [15:0] addr;
    reg  [15:0] wdata;
    wire [15:0] rdata;

    dmem dut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        mem_read = 1'b0; mem_write = 1'b0; addr = 16'h0000; wdata = 16'h0000;
        #10;

        // Write 16'hBEEF to address 16'h0004
        @(negedge clk);
        mem_write = 1'b1; mem_read = 1'b0; addr = 16'h0004; wdata = 16'hBEEF;
        @(posedge clk); #1;

        // Stop writing and read back address 16'h0004 with mem_read = 1
        @(negedge clk);
        mem_write = 1'b0; mem_read = 1'b1; addr = 16'h0004;
        #10;

        // Verify mem_read = 0 forces rdata to 16'h0000
        mem_read = 1'b0;
        #10;

        // Read an untouched address (should be 16'h0000)
        mem_read = 1'b1; addr = 16'h0008;
        #10;

        $stop;
    end
endmodule