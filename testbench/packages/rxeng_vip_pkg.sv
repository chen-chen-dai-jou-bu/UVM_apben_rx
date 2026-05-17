//-----------------------------------------------------------------------------
// File Name : testbench/packages/rxeng_vip_pkg.sv
// Function  : Manage compile order for all TB SystemVerilog files (HW2)
// NOTE      : DO NOT include test classes in this package
//-----------------------------------------------------------------------------

package rxeng_vip_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // ---------- Common ----------
  `include "packages/common.svh"
  `include "packages/packet_base_trans.sv"
  `include "packages/enable_cfg.sv"

  // ---------- RX transactions & sequences ----------
  `include "agent_rx/transactions/rx_payload_body.sv"
  `include "agent_rx/transactions/rx_req_trans.sv"
  `include "agent_rx/transactions/rx_rsp_trans.sv"
  `include "agent_rx/sequences/rx_sequence.sv"
  `include "agent_rx/sequences/rx_no_enable_seq.sv"
  `include "tests/rxseq_launcher.sv"


  // ---------- RX agent ----------
  `include "agent_rx/rx_driver.sv"
  `include "agent_rx/rx_in_monitor.sv"
  `include "agent_rx/rx_out_monitor.sv"
  `include "agent_rx/rx_agent.sv"

  // ---------- RX env / sb / cov ----------
  `include "tb_env/rx_ref_model.sv"
  `include "tb_env/rx_coverage.sv"
  `include "tb_env/rx_scoreboard.sv"
  `include "tb_env/rx_env.sv"

  // ---------- APB transactions & sequences ----------
  `include "agent_apb/transactions/apb_bus_trans.sv"
  `include "agent_apb/sequences/apb_sequence.sv"

  // ---------- APB agent ----------
  `include "agent_apb/apb_driver.sv"
  `include "agent_apb/apb_monitor.sv"
  `include "agent_apb/apb_agent.sv"

  // ---------- APB env / sb / cov ----------
  `include "tb_env/apb_scoreboard.sv"
  `include "tb_env/apb_coverage.sv"

  // ---------- APBRX integrated env ----------
  `include "tb_env/apbrx_env.sv"

endpackage : rxeng_vip_pkg