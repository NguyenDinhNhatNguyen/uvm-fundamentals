//***************************************************************************************************************
// Top level module: DUT, interface and virtual interface handles in the config db.
//***************************************************************************************************************
`timescale 1ns/1ps

import uvm_pkg::*;
import db_test_pkg::*;

`include "uvm_macros.svh"
`ifndef DB_N
`define DB_N 8
`endif

module top;

  wire clk;
  wire rst;

  clk_rst_if clk_rst_if0(.clk(clk), .rst(rst));
  db_if     db_if0(.clk(clk), .rst(rst));

  debouncer #(.N(`DB_N)) dut0 (
    .clk  (clk),
    .rst  (rst),
    .din  (db_if0.din),
    .dout (db_if0.dout),
    .rise (db_if0.rise),
    .fall (db_if0.fall)
  );

  initial begin
    uvm_config_db #(virtual clk_rst_if)::set(null, "*", "CLK_RST_VIF", clk_rst_if0);
    uvm_config_db #(virtual db_if)::set(null, "*", "DB_VIF", db_if0);
    uvm_config_db #(int unsigned)::set(null, "*", "DB_N", `DB_N);
    run_test();
  end

endmodule
