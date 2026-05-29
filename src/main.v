// main.v
module cache_read_only(
  clk, reset, data_out
);
parameter cacheSize     = 2048;
parameter ramSize       = 4096;
parameter blockSize     = 32;
parameter cacheLines    = 64;
parameter cacheLineBits = 6;
parameter ramBits       = 12;
parameter blockBits     = 5;
parameter tagBits       = 1;

input  clk, reset;
output [7:0] data_out;

// Gerador de enderecos
reg [26:0] slow_cnt;
reg [2:0]  seq_idx;
reg [ramBits-1:0] address;

wire [cacheLineBits-1:0] line;
wire [blockBits-1:0]     blk;
wire [tagBits-1:0]       tag;

assign tag  = address[ramBits-1 : blockBits+cacheLineBits];
assign line = address[blockBits+cacheLineBits-1 : blockBits];
assign blk  = address[blockBits-1 : 0];

wire Twr, Dwr, Rwr, END, Cnt, c, v, MuxSel, Done, Miss;
wire [7:0]           Ram2Cache;
wire [blockBits-1:0] Mux1, Muxout;
wire [tagBits-1:0]   Tout;
wire [7:0]           Cache2out;

fsm FSM(
  .clk(clk), .reset(reset),
  .c(c), .v(v), .END(END),
  .Twr(Twr), .Dwr(Dwr), .Rwr(Rwr),
  .Cnt(Cnt), .Mux(MuxSel), .Done(Done), .Miss(Miss)
);

valid #(cacheLineBits, cacheLines)
  V(.clk(clk), .line(line), .reset(reset), .wr(Twr), .dout(v));

Mtag #(cacheLineBits, tagBits, cacheLines)
  TM(.clk(clk), .reset(reset), .wr(Twr), .line(line), .din(tag), .dout(Tout));

assign c = (tag == Tout);

datacache #(blockBits, cacheLineBits, cacheSize)
  dcache(.clk(clk), .line(line), .blk(Muxout), .din(Ram2Cache), .wr(Dwr), .dout(Cache2out));

ram #(ramBits, ramSize)
  R(.clk(clk), .addr({tag, line, Mux1}), .din(8'd0), .wr(Rwr), .dout(Ram2Cache), .reset(reset));

mux #(blockBits)
  DataMux(.din_0(blk), .din_1(Mux1), .sel(MuxSel), .mux_out(Muxout));

counter #(blockBits, blockSize)
  count(.out(Mux1), .clk(clk), .reset(Cnt), .End(END));

assign data_out = Cache2out;

endmodule
