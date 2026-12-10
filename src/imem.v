
module imem (
    input  [15:0] addr,
    output [15:0] instr
);
    reg [15:0] rom [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            rom[i] = 16'h0000;
        end
        rom[0] = 16'h1120;
        rom[1] = 16'h2340;
        rom[2] = 16'h3560;
        rom[3] = 16'h0000;
    end

    assign instr = rom[addr[7:0]];
endmodule