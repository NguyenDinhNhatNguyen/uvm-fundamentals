//***************************************************************************************************************
// Top level module: DUT, interface and virtual interface handles in the config db.
// fifo_if, the DUT and sf_cfg use the same DATA_W, DEPTH, AF_LEVEL and AE_LEVEL.
//***************************************************************************************************************
`timescale 1ns/1ps

import uvm_pkg::*;
import sf_test_pkg::*;

`include "uvm_macros.svh"

module top;

  wire clk;
  wire rst;

  clk_rst_if clk_rst_if0(.clk(clk), .rst(rst));
  fifo_if    #(.DATA_W(8), .DEPTH(16), .AF_LEVEL(14), .AE_LEVEL(2)) fifo_if0(.clk(clk), .rst(rst));

  sync_fifo #(.DATA_W(8), .DEPTH(16), .AF_LEVEL(14), .AE_LEVEL(2)) dut0 (
    .clk       (clk),
    .rst       (rst),
    .wr_en     (fifo_if0.wr_en),
    .wr_data   (fifo_if0.wr_data),
    .rd_en     (fifo_if0.rd_en),
    .rd_data   (fifo_if0.rd_data),
    .full      (fifo_if0.full),
    .empty     (fifo_if0.empty),
    .almost_full  (fifo_if0.almost_full),
    .almost_empty (fifo_if0.almost_empty),
    .count     (fifo_if0.count),
    .overflow  (fifo_if0.overflow),
    .underflow (fifo_if0.underflow)
  );

  initial begin
    uvm_config_db #(virtual clk_rst_if)::set(null, "*", "CLK_RST_VIF", clk_rst_if0);
    uvm_config_db #(virtual fifo_if)::set(null, "*", "FIFO_VIF", fifo_if0);
    run_test();
  end

endmodule
