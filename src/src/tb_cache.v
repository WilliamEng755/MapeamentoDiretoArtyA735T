`timescale 1ns/1ps

module tb_cache;

// --- DUT com slow_cnt reduzido para simulacao ---
// Sobrescreve o parametro interno nao exposto via override de localparam nao e possivel,
// entao instanciamos um DUT dedicado com TICK menor (veja abaixo).

reg  clk, reset;
wire led_hit, led_miss;
wire led_addr22, led_addr26, led_addr16, led_addr3, led_addr18;

// Instancia o DUT
cache_read_only_tb DUT (
    .clk(clk), .reset(reset),
    .led_hit(led_hit), .led_miss(led_miss),
    .led_addr22(led_addr22), .led_addr26(led_addr26),
    .led_addr16(led_addr16), .led_addr3(led_addr3),
    .led_addr18(led_addr18)
);

// Clock 10ns (100 MHz)
initial clk = 0;
always #5 clk = ~clk;

// Dump para GTKWave
initial begin
    $dumpfile("tb_cache.vcd");
    $dumpvars(0, tb_cache);
end

// Sequencia de teste
initial begin
    reset = 1;
    #40;
    reset = 0;

    // Aguarda 10 ciclos de endereco (TICK=20 ciclos cada)
    // 10 * 20 * 10ns = 2000ns
    #20000;

    $display("Simulacao concluida.");
    $finish;
end

// Monitor de eventos
always @(posedge clk) begin
    if (led_hit)   $display("t=%0t  HIT  addr=%0d", $time, DUT.address);
    if (led_miss)  $display("t=%0t  MISS addr=%0d", $time, DUT.address);
end

endmodule


// -------------------------------------------------------
// Copia do cache_read_only com TICK reduzido para simulacao
// (substitui 100_000_000 por 20 ciclos)
// -------------------------------------------------------
module cache_read_only_tb(
    clk, reset, led_hit, led_miss,
    led_addr22, led_addr26, led_addr16, led_addr3, led_addr18
);
parameter cacheSize     = 16;
parameter ramSize       = 32;
parameter blockSize     = 2;
parameter cacheLines    = 8;
parameter cacheLineBits = 3;
parameter ramBits       = 5;
parameter blockBits     = 1;
parameter tagBits       = 1;
parameter TICK          = 20; // ciclos por endereco (era 100_000_000)

input  clk, reset;
output led_hit, led_miss, led_addr22, led_addr26, led_addr16, led_addr3, led_addr18;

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

// Mtag inline
reg [tagBits-1:0] tag_mem0, tag_mem1, tag_mem2, tag_mem3,
                  tag_mem4, tag_mem5, tag_mem6, tag_mem7;
always @(posedge clk or posedge reset) begin
    if (reset) begin
        tag_mem0<=0; tag_mem1<=0; tag_mem2<=0; tag_mem3<=0;
        tag_mem4<=0; tag_mem5<=0; tag_mem6<=0; tag_mem7<=0;
    end
    else if (Twr) case (line)
        3'd0: tag_mem0 <= tag;
        3'd1: tag_mem1 <= tag;
        3'd2: tag_mem2 <= tag;
        3'd3: tag_mem3 <= tag;
        3'd4: tag_mem4 <= tag;
        3'd5: tag_mem5 <= tag;
        3'd6: tag_mem6 <= tag;
        3'd7: tag_mem7 <= tag;
    endcase
end
assign Tout = (line==0) ? tag_mem0 : (line==1) ? tag_mem1 :
              (line==2) ? tag_mem2 : (line==3) ? tag_mem3 :
              (line==4) ? tag_mem4 : (line==5) ? tag_mem5 :
              (line==6) ? tag_mem6 : tag_mem7;
assign c = (tag == Tout);

datacache #(blockBits, cacheLineBits, cacheSize)
    dcache(.clk(clk), .line(line), .blk(Muxout), .din(Ram2Cache), .wr(Dwr), .dout(Cache2out));

ram #(ramBits, ramSize)
    R(.clk(clk), .addr({tag, line, Mux1}), .din(8'd0), .wr(Rwr), .dout(Ram2Cache), .reset(reset));

mux #(blockBits)
    DataMux(.din_0(blk), .din_1(Mux1), .sel(MuxSel), .mux_out(Muxout));

counter #(blockBits, blockSize)
    count(.out(Mux1), .clk(clk), .reset(Cnt), .End(END));

// LEDs hit/miss com timer reduzido (TICK ciclos)
reg [26:0] timer_hit, timer_miss;
always @(posedge clk or posedge reset) begin
    if (reset) begin timer_hit <= 0; timer_miss <= 0; end
    else begin
        if (Done)             timer_hit  <= TICK;
        else if (|timer_hit)  timer_hit  <= timer_hit  - 1;
        if (Miss)             timer_miss <= TICK;
        else if (|timer_miss) timer_miss <= timer_miss - 1;
    end
end

assign led_hit  = |timer_hit;
assign led_miss = |timer_miss;

// LEDs de endereco
reg [26:0] timer_22, timer_26, timer_16, timer_3, timer_18;
wire addr_is_22 = (slow_cnt == 0) & (address == 5'd22);
wire addr_is_26 = (slow_cnt == 0) & (address == 5'd26);
wire addr_is_16 = (slow_cnt == 0) & (address == 5'd16);
wire addr_is_3  = (slow_cnt == 0) & (address == 5'd3);
wire addr_is_18 = (slow_cnt == 0) & (address == 5'd18);

always @(posedge clk or posedge reset) begin
    if (reset) begin timer_22<=0; timer_26<=0; timer_16<=0; timer_3<=0; timer_18<=0; end
    else begin
        if (addr_is_22)       timer_22 <= TICK;
        else if (|timer_22)   timer_22 <= timer_22 - 1;
        if (addr_is_26)       timer_26 <= TICK;
        else if (|timer_26)   timer_26 <= timer_26 - 1;
        if (addr_is_16)       timer_16 <= TICK;
        else if (|timer_16)   timer_16 <= timer_16 - 1;
        if (addr_is_3)        timer_3  <= TICK;
        else if (|timer_3)    timer_3  <= timer_3  - 1;
        if (addr_is_18)       timer_18 <= TICK;
        else if (|timer_18)   timer_18 <= timer_18 - 1;
    end
end

assign led_addr22 = |timer_22;
assign led_addr26 = |timer_26;
assign led_addr16 = |timer_16;
assign led_addr3  = |timer_3;
assign led_addr18 = |timer_18;

endmodule
