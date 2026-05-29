// Mtag.v - Cache tag memory
module Mtag (clk, line, din, wr, dout, reset);
parameter bitsLinesCache = 3;
parameter bitsTag        = 1;
parameter linesCache     = 8;

input clk;
input  [bitsLinesCache-1:0] line;
input  [bitsTag-1:0]        din;
input  wr;
output reg [bitsTag-1:0]    dout;
input  reset;

reg [bitsTag-1:0] mem [0:linesCache-1];

integer i;
always @(posedge clk) begin
    if (reset)
        for (i = 0; i < linesCache; i = i + 1) mem[i] <= 0;
    else if (wr)
        mem[line] <= din;
end

always @(*) dout = mem[line];

endmodule
