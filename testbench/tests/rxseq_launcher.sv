//------------------------------------------------------------------------------
// File Name  : testbench/tests/rxseq_launcher.sv
// Class Name : rxseq_launcher
// Function   : Reuse HW1 rx_test main_phase "sequence start" behavior
//------------------------------------------------------------------------------

`ifndef RXSEQ_LAUNCHER_SV
`define RXSEQ_LAUNCHER_SV

`include "uvm_macros.svh"
import uvm_pkg::*;

import rxeng_vip_pkg::*;

class rxseq_launcher extends uvm_object;
  `uvm_object_utils(rxseq_launcher)

  rx_sequence_c m_seq;

  function new(string name = "rxseq_launcher");
    super.new(name);
  endfunction

  virtual task launch_seq(uvm_sequencer_base sqr_handle,
                          int unsigned      repeat_count = 1,
                          uvm_phase         phase = null);

    if (sqr_handle == null) begin
      `uvm_fatal("RXSEQ_LAUNCH", "sqr_handle is null, cannot start sequence")
    end

    for (int i = 0; i < repeat_count; i++) begin
      m_seq = rx_sequence_c::type_id::create($sformatf("m_seq_%0d", i));

      if (m_seq == null) begin
        `uvm_fatal("RXSEQ_LAUNCH", "Factory create rx_sequence_c failed (m_seq is null)")
      end

      `uvm_info("RXSEQ_LAUNCH",
                $sformatf("Launching %0s (type=%0s) on %0s, iter=%0d/%0d",
                          m_seq.get_name(), m_seq.get_type_name(),
                          sqr_handle.get_full_name(), i+1, repeat_count),
                UVM_MEDIUM)

      m_seq.start(sqr_handle);
    end
  endtask : launch_seq

endclass : rxseq_launcher

`endif