// fsm.v - Cache FSM (Finite State Machine)
// States: RESET -> ReadTag -> ReadData -> ReadTag
//                          -> ReadBlk  -> UpdateTag -> ReadTag
module fsm(
  input  wire clk, reset, c, v, END,
  output reg  Twr, Dwr, Rwr, Cnt, Mux, Done, Miss
);

reg [2:0] state;

parameter ReadTag   = 3'b000,
          ReadData  = 3'b001,
          ReadBlk   = 3'b010,
          UpdateTag = 3'b011,
          RESET     = 3'b100;

// State register (synchronous reset)
always @(posedge clk or posedge reset) begin
  if (reset)
    state <= RESET;
  else
    case (state)
      RESET:     state <= ReadTag;
      ReadTag:   if (c && v) state <= ReadData;
                 else        state <= ReadBlk;
      ReadData:  state <= ReadTag;
      ReadBlk:   if (END) state <= UpdateTag;
                 else     state <= ReadBlk;
      UpdateTag: state <= ReadTag;
    endcase
end

// Output logic
always @(*) begin
  Cnt  = (state == ReadTag);            // reset counter
  Twr  = (state == UpdateTag);          // write tag to cache
  Dwr  = (state == ReadBlk);            // write data to cache
  Rwr  = 0;                             // never write to RAM
  Mux  = (state == ReadBlk);            // select counter address
  Done = (state == ReadData);           // hit: data ready
  Miss = (state == ReadTag) & ~(c & v); // pulso de 1 ciclo ao detectar miss
end

endmodule