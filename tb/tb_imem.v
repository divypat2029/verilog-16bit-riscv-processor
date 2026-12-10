
`timescale 1ns/1ps
module tb_imem;
    reg  [15:0] addr;
    wire [15:0] instr;

    imem dut (
        .addr(addr),
        .instr(instr)
    );

    initial begin
        addr = 16'd0; #10;
        addr = 16'd1; #10;
        addr = 16'd2; #10;
        addr = 16'd3; #10;
        $stop;
    end
endmodule