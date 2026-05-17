/***************************************************************************
 * Design Name      : RX Engine Interface (HW2 version)
 * Function         : Bundle signals for RX Engine DUT and UVM testbench
 * File Name        : testbench/interfaces/rx_intf.sv ***************************************************************************/

interface rx_intf (
  input bit clk,
  input bit rst_n,
  input bit init_done
);

  // --------------------------------------------------------------------
  // RX input signals (TB -> DUT)
  // --------------------------------------------------------------------
  logic         rxdv;       // Receive-data valid indicator
  logic  [7:0]  rxd;        // Serial 8-bit data input

  // --------------------------------------------------------------------
  // RX output signals (DUT -> TB)
  // --------------------------------------------------------------------
  logic         valid_out;  // One-cycle pulse when data_out is updated
  logic         last;       // One-cycle pulse marking final 32-bit word
  logic  [9:0]  byte_cnt;   // Receive Byte Count
  logic [31:0]  data_out;   // Parallel 32-bit output

  // --------------------------------------------------------------------
  // Interface tasks (HW2)
  // --------------------------------------------------------------------
  task initialize();
    rxdv <= 1'b0;
    rxd  <= 8'h00;
  endtask

  task wait_reset();
    wait (rst_n === 1'b0);
  endtask

  task wait_init_done();
    wait (init_done === 1'b1);
  endtask

  // --------------------------------------------------------------------
  // Modports
  // --------------------------------------------------------------------
  modport dut (
    input  rxdv, rxd,
    output valid_out, last, byte_cnt, data_out
  );

  modport tb (
    input  rst_n, init_done, valid_out, last, byte_cnt, data_out,
    output rxdv, rxd
  );

endinterface : rx_intf