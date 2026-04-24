// main.v
module cache_read_only(
  clk, reset, led_hit, led_miss, led_addr22, led_addr26, led_addr16, led_addr3, led_addr18
);
parameter cacheSize     = 8192; // cacheLines * blockSize
parameter ramSize       = 16384;
parameter blockSize     = 64;
parameter cacheLines    = 128;
parameter cacheLineBits = 7;
parameter ramBits       = 14;
parameter blockBits     = 6;
parameter tagBits       = 1;  // ramBits - cacheLineBits - blockBits

input  clk, reset;
output led_hit, led_miss, led_addr22, led_addr26, led_addr16, led_addr3, led_addr18;

// Gerador de enderecos: sequencia da imagem
reg [26:0] slow_cnt;
reg [2:0]  seq_idx;
reg [ramBits-1:0] address;

always @(posedge clk or posedge reset) begin
  if (reset) begin slow_cnt <= 0; seq_idx <= 0; address <= 14'd642; end
  else if (slow_cnt == 27'd100_000_000) begin
    slow_cnt <= 0;
    seq_idx  <= (seq_idx == 7) ? 0 : seq_idx + 1;
    case (seq_idx)
      0: address <= 14'd642;
      1: address <= 14'd1282;
      2: address <= 14'd642;
      3: address <= 14'd1282;
      4: address <= 14'd960;
      5: address <= 14'd8835;
      6: address <= 14'd960;
      7: address <= 14'd962;
    endcase
  end else slow_cnt <= slow_cnt + 1;
end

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

// LEDs hit/miss com timer para visibilidade
reg [26:0] timer_hit, timer_miss;
always @(posedge clk or posedge reset) begin
  if (reset) begin timer_hit <= 0; timer_miss <= 0; end
  else begin
    if (Done)             timer_hit  <= 27'd100_000_000;
    else if (|timer_hit)  timer_hit  <= timer_hit  - 1;
    if (Miss)             timer_miss <= 27'd100_000_000;
    else if (|timer_miss) timer_miss <= timer_miss - 1;
  end
end

assign led_hit  = |timer_hit;
assign led_miss = |timer_miss;

// LEDs de endereço direto na comparação
assign led_addr22 = (address == 14'd642);
assign led_addr26 = (address == 14'd1282);
assign led_addr16 = (address == 14'd960);
assign led_addr3  = (address == 14'd8835);
assign led_addr18 = (address == 14'd962);

endmodule
