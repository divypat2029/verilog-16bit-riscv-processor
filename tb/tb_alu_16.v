
`timescale 1ns/1ps
module tb_alu_16;
    reg  [15:0] a, b;
    reg  [2:0]  alu_ctrl;
    wire [15:0] result;
    wire        zero;

    alu_16 dut (
        .a(a), .b(b), .alu_ctrl(alu_ctrl),
        .result(result), .zero(zero)
    );

    initial begin
        a = 16'd15; b = 16'd10; alu_ctrl = 3'b000; #10; // ADD -> 25
        alu_ctrl = 3'b001; #10;                        // SUB -> 5
        alu_ctrl = 3'b010; #10;                        // AND -> 10
        alu_ctrl = 3'b011; #10;                        // OR  -> 15
        a = 16'd7; b = 16'd7; alu_ctrl = 3'b001; #10;  // SUB -> 0 (zero=1)
        $stop;
    end
endmodule