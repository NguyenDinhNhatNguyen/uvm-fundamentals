// Synchronous FIFO, first-word fall-through read. See docs/spec.md.
module sync_fifo #(
  parameter int DATA_W = 8,
  parameter int DEPTH  = 16,   // power of 2
  parameter int AF_LEVEL = DEPTH - 2,   // almost_full when count >= AF_LEVEL
  parameter int AE_LEVEL = 2            // almost_empty when count <= AE_LEVEL
) (
  input  logic                       clk,
  input  logic                       rst,        // synchronous, active high
  input  logic                       wr_en,
  input  logic [DATA_W-1:0]          wr_data,
  input  logic                       rd_en,
  output logic [DATA_W-1:0]          rd_data,
  output logic                       full,
  output logic                       empty,
  output logic                       almost_full,
  output logic                       almost_empty,
  output logic [$clog2(DEPTH):0]     count,
  output logic                       overflow,   // pulse after a dropped write
  output logic                       underflow   // pulse after a dropped read
);

  localparam int AW = $clog2(DEPTH);

  logic [DATA_W-1:0] mem [DEPTH];
  logic [AW-1:0]     wptr, rptr;
  logic [AW:0]       cnt;

  assign full    = (cnt == DEPTH);
  assign empty   = (cnt == 0);
  assign almost_full  = (cnt > AF_LEVEL);   // BUG: one entry late, should be >=
  assign almost_empty = (cnt <= AE_LEVEL);
  assign count   = cnt;
  assign rd_data = mem[rptr];

  wire do_wr = wr_en && !full;
  wire do_rd = rd_en && !empty;

  always_ff @(posedge clk) begin
    if (rst) begin
      wptr      <= '0;
      rptr      <= '0;
      cnt       <= '0;
      overflow  <= 1'b0;
      underflow <= 1'b0;
    end else begin
      overflow  <= wr_en && full;
      underflow <= rd_en && empty;
      if (do_wr) begin
        mem[wptr] <= wr_data;
        wptr      <= wptr + 1'b1;
      end
      if (do_rd) rptr <= rptr + 1'b1;
      case ({do_wr, do_rd})
        2'b10:   cnt <= cnt + 1'b1;
        2'b01:   cnt <= cnt - 1'b1;
        default: cnt <= cnt;
      endcase
    end
  end

endmodule
