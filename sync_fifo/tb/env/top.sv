//***************************************************************************************************************
// Top level module: DUT, interface and virtual interface handles in the config db.
// fifo_if, the DUT and sf_cfg use the same DEPTH, AF_LEVEL and AE_LEVEL: SF_DEPTH, SF_AF, SF_AE (vlog +define+).
//***************************************************************************************************************
`timescale 1ns/1ps

import uvm_pkg::*;
import sf_test_pkg::*;

`include "uvm_macros.svh"
`ifndef SF_DEPTH
`define SF_DEPTH 16
`endif
`ifndef SF_AF
`define SF_AF 14
`endif
`ifndef SF_AE
`define SF_AE 2
`endif

module top;

  wire clk;
  wire rst;

  clk_rst_if clk_rst_if0(.clk(clk), .rst(rst));
  fifo_if    fifo_if0(.clk(clk), .rst(rst));

  sync_fifo #(.DATA_W(8), .DEPTH(`SF_DEPTH), .AF_LEVEL(`SF_AF), .AE_LEVEL(`SF_AE)) dut0 (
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
    uvm_config_db #(int unsigned)::set(null, "*", "SF_DEPTH", `SF_DEPTH);
    uvm_config_db #(int unsigned)::set(null, "*", "SF_AF", `SF_AF);
    uvm_config_db #(int unsigned)::set(null, "*", "SF_AE", `SF_AE);
    run_test();
  end

endmodule
