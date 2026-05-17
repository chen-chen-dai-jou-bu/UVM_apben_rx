`include "uvm_macros.svh"
import uvm_pkg::*;
import rxeng_vip_pkg::*;

class apbrx_test extends uvm_test;
  `uvm_component_utils(apbrx_test)

  // --------------------------------------------------------------------------
  // Handles
  // --------------------------------------------------------------------------
  apbrx_env_c     m_apbrx_env;
  rxseq_launcher  m_launcher;
  enable_cfg_c    m_encfg;
  apb_sequence_c  m_apb_seq;

  //  --------------------------------------------------------------------------
  int  covered_bins;
  int  total_bins;
  real cov_pct;

  real apb_grp_cov;

  // --------------------------------------------------------------------------
  // Constructor
  // --------------------------------------------------------------------------
  function new(string name = "apbrx_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // --------------------------------------------------------------------------
  // build_phase
  // --------------------------------------------------------------------------
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    m_apbrx_env = apbrx_env_c::type_id::create("m_apbrx_env", this);
    m_launcher  = rxseq_launcher::type_id::create("m_launcher");
    m_encfg     = enable_cfg_c::type_id::create("m_encfg");

    uvm_config_db#(enable_cfg_c)::set(this, "*", "cfg_handle", m_encfg);

    uvm_config_db#(int)::set(this, "*", "apb_packet_length", 7);
    uvm_config_db#(int)::set(this, "*", "apb_batch_id", 0);

    // Optional override
    // rx_sequence_c::type_id::set_type_override(rx_no_enable_seq_c::get_type());
  endfunction

  // --------------------------------------------------------------------------
  // end_of_elaboration_phase
  // --------------------------------------------------------------------------
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);

    // Topology
    uvm_default_printer.knobs.depth = 3;
    uvm_top.print_topology();

    // print RX env only
    uvm_default_printer.knobs.depth = 2;
    m_apbrx_env.m_rx_env.print();
  endfunction

  // --------------------------------------------------------------------------
  // main_phase
  // --------------------------------------------------------------------------
  virtual task main_phase(uvm_phase phase);
    phase.raise_objection(this);

    // 1) APB master seq
    m_apb_seq = apb_sequence_c::type_id::create("m_apb_seq");
    m_apb_seq.start(m_apbrx_env.m_apb_agt.m_sqr);

    // 2) RX sequences (50)
    m_launcher.launch_seq(m_apbrx_env.m_rx_env.m_rx_agt.m_sqr, 50, phase);

    phase.drop_objection(this);
  endtask

  // --------------------------------------------------------------------------
  // shutdown_phase
  // --------------------------------------------------------------------------
  virtual task shutdown_phase(uvm_phase phase);
    super.shutdown_phase(phase);

    // RX coverage (HW1 style)
    cov_pct = m_apbrx_env.m_rx_env.m_rx_cov.covgrp.get_inst_coverage(covered_bins, total_bins);

    `uvm_info("COV_APBRX",
              $sformatf("INST_Coverage = %0.2f%% --> Covered = %0d, Total = %0d",
                        cov_pct, covered_bins, total_bins),
              UVM_NONE)

    `uvm_info("COV_APBRX",
              $sformatf("LEN_CP Coverage = %0.2f%%",
                        m_apbrx_env.m_rx_env.m_rx_cov.covgrp.len_cp.get_coverage()),
              UVM_NONE)

    `uvm_info("COV_APBRX",
              $sformatf("VLD_CP Coverage = %0.2f%%",
                        m_apbrx_env.m_rx_env.m_rx_cov.covgrp.vld_cp.get_coverage()),
              UVM_NONE)

    `uvm_info("COV_APBRX",
              $sformatf("LENXVLD Coverage = %0.2f%%",
                        m_apbrx_env.m_rx_env.m_rx_cov.covgrp.lenXvld.get_coverage()),
              UVM_NONE)

    // APB coverage
    `uvm_info("COV_APBRX",
              $sformatf("PWRITE_CP Coverage = %0.2f%%",
                        m_apbrx_env.m_apb_cov.apb_cg.pwrite_cp.get_coverage()),
              UVM_NONE)

    `uvm_info("COV_APBRX",
              $sformatf("PRDATA_CP Coverage = %0.2f%%",
                        m_apbrx_env.m_apb_cov.apb_cg.prdata_cp.get_coverage()),
              UVM_NONE)

    apb_grp_cov = m_apbrx_env.m_apb_cov.apb_cg.get_coverage();

    `uvm_info("COV_APBRX",
              $sformatf("APB_GRP Coverage = %0.2f%%", apb_grp_cov),
              UVM_NONE)
  endtask

  // --------------------------------------------------------------------------
  // report_phase
  // --------------------------------------------------------------------------
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    `uvm_info("TEST", m_apbrx_env.m_rx_env.m_rx_sb.convert2string(), UVM_NONE)
    `uvm_info("TEST", m_apbrx_env.m_apb_sb.convert2string(),         UVM_NONE)
  endfunction

endclass : apbrx_test