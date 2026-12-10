module dmem (
    input         clk,
    input         mem_read,
    input         mem_write,
    input  [15:0] addr,
    input  [15:0] wdata,
    output [15:0] rdata
);
    reg [15:0] ram [0:255];
    integer i;

    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            ram[i] = 16'h0000;
        end
    end

    always @(posedge clk) begin
        if (mem_write) begin
            ram[addr[7:0]] <= wdata;
        end
    end

    assign rdata = mem_read ? ram[addr[7:0]] : 16'h0000;
endmodule
