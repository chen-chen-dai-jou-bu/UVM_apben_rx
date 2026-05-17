//-----------------------------------------------------------------------------
// File Name : testbench/tb_env/uvmtb_apbrx.sv
// Function  : Top-level UVM testbench for APB+RX DUT (HW2)
// Steps     :
//   1) Generate clk / rst_n / init_done
//   2) Instantiate rx_intf + apb_intf
//   3) Instantiate DUT apben_rx and connect to both interfaces
//   4) FSDB dump
//   5) Register interfaces into uvm_config_db ("rx_vif", "apb_vif")
//   6) run_test()
//-----------------------------------------------------------------------------

`timescale 1ns/1ps

module uvmtb_apbrx;

  // ------------------------------------------------------------
  // Clock / Reset / Init_done
  // ------------------------------------------------------------
  logic clk;
  logic rst_n;
  logic init_done;

  // 50 MHz clock: period = 20ns
  initial begin
    clk = 1'b0;
    forever #10 clk = ~clk;
  end

  // Reset + init_done behavior
  //   - rst_n
  //   - init_done
  initial begin
    rst_n     = 1'b0;
    init_done = 1'b0;
    #40;
    rst_n     = 1'b1;
    init_done = 1'b1;
  end

  // ------------------------------------------------------------
  // Instantiate interfaces
  // ------------------------------------------------------------
  rx_intf  rx_if  (.clk(clk), .rst_n(rst_n), .init_done(init_done));
  apb_intf apb_if (.clk(clk), .rst_n(rst_n), .init_done(init_done));

  // ------------------------------------------------------------
  // Instantiate DUT (HW2 top = apben_rx)
  // ------------------------------------------------------------
  apben_rx dut (
    .clk       (clk),
    .rst_n     (rst_n),

    // Converter Input
    .rxdv      (rx_if.rxdv),
    .rxd       (rx_if.rxd),

    // APB Register Input
    .psel      (apb_if.psel),
    .paddr     (apb_if.paddr),
    .pwdata    (apb_if.pwdata),
    .pwrite    (apb_if.pwrite),
    .penable   (apb_if.penable),
    .pstrb     (apb_if.pstrb),

    // Converter Output
    .valid_out (rx_if.valid_out),
    .last      (rx_if.last),
    .byte_cnt  (rx_if.byte_cnt),
    .data_out  (rx_if.data_out),

    // APB Register Output
    .pready    (apb_if.pready),
    .prdata    (apb_if.prdata)
  );

  // ------------------------------------------------------------
  // FSDB dump (Debussy / Verdi)
  // ------------------------------------------------------------
  initial begin
    $fsdbDumpfile("uvm_apbrx.fsdb");
    $fsdbDumpvars(0, uvmtb_apbrx);
    $fsdbDumpMDA();
  end

  // ------------------------------------------------------------
  // Publish virtual interfaces + run_test
  // ------------------------------------------------------------
  initial begin
    // Publish VIFs
    uvm_config_db#(virtual rx_intf )::set(null, "*", "rx_vif",  rx_if);
    uvm_config_db#(virtual apb_intf)::set(null, "*", "apb_vif", apb_if);

    // Start UVM
    run_test();
  end

endmodule