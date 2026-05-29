`timescale 1ns/1ps

module tb_cache;

reg  clk, reset;
wire [7:0] data_out;
wire hit, miss;

cache_read_only_tb DUT (
    .clk(clk), .reset(reset), .data_out(data_out), .hit(hit), .miss(miss)
);

initial clk = 0;
always #5 clk = ~clk;

initial begin
    $dumpfile("tb_cache.vcd");
    $dumpvars(0, tb_cache);
end

initial begin
    reset = 1; #40;
    reset = 0;
    #50000;
    $display("Simulacao concluida.");
    $finish;
end

always @(posedge clk) begin
    if (hit)  $display("t=%0t  HIT  addr=%0d  data=%0d", $time, DUT.address, data_out);
    if (miss) $display("t=%0t  MISS addr=%0d",            $time, DUT.address);
end

endmodule


module cache_read_only_tb(clk, reset, data_out, hit, miss);
parameter cacheSize     = 16;
parameter ramSize       = 32;
parameter blockSize     = 2;
parameter cacheLines    = 8;
parameter cacheLineBits = 3;
parameter ramBits       = 5;
parameter blockBits     = 1;
parameter tagBits       = 1;
parameter TICK          = 20;

input  clk, reset;
output [7:0] data_out;
output hit, miss;

reg [26:0] slow_cnt;
reg [2:0]  seq_idx;
reg [ramBits-1:0] address;

always @(posedge clk or posedge reset) begin
    if (reset) begin slow_cnt <= 0; seq_idx <= 0; address <= 5'd22; end
    else if (slow_cnt == TICK - 1) begin
        slow_cnt <= 0;
        seq_idx  <= (seq_idx == 7) ? 0 : seq_idx + 1;
        case (seq_idx)
            0: address <= 5'd22;
            1: address <= 5'd26;
            2: address <= 5'd22;
            3: address <= 5'd26;
            4: address <= 5'd16;
            5: address <= 5'd3;
            6: address <= 5'd16;
            7: address <= 5'd18;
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

assign data_out = Cache2out;
assign hit      = Done;
assign miss     = Miss;

endmodule
