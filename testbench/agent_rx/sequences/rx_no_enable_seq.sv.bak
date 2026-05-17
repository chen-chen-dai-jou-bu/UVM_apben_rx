/*********************************************************************************
 * File Name  : rx_no_enable_seq.sv
 * Class Name : rx_no_enable_seq_c
 * Function   :
 *   - Derived RX sequence for HW2
 *   - Override send_enable_cmd() with empty body to disable original step1
 *********************************************************************************/

class rx_no_enable_seq_c extends rx_sequence_c;
  `uvm_object_utils(rx_no_enable_seq_c)

  function new(string name = "");
    super.new(name);
  endfunction

  // ------------------------------------------------------------
  // Override: disable enable command
  // ------------------------------------------------------------
  virtual task send_enable_cmd();
    `uvm_info("NO_ENABLE", "send_enable_cmd() disabled in rx_no_enable_seq_c", UVM_LOW)
  endtask : send_enable_cmd

endclass : rx_no_enable_seq_c