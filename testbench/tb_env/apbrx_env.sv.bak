/******************************************************************************
 * File Name  : apbrx_env.sv
 * Class Name : apbrx_env_c
 * Function   : HW2 env = reuse rx_env + APB agent/scoreboard/coverage
 *****************************************************************************/

class apbrx_env_c extends uvm_env;
  `uvm_component_utils(apbrx_env_c)

  rx_env_c         m_rx_env;    // reuse HW1 rx_env
  apb_agent_c      m_apb_agt;   // APB agent
  apb_scoreboard_c m_apb_sb;    // APB scoreboard
  apb_coverage_c   m_apb_cov;   // APB coverage

  function new(string name = "apbrx_env_c", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    m_rx_env  = rx_env_c        ::type_id::create("m_rx_env",  this);
    m_apb_agt = apb_agent_c     ::type_id::create("m_apb_agt", this);
    m_apb_sb  = apb_scoreboard_c::type_id::create("m_apb_sb",  this);
    m_apb_cov = apb_coverage_c  ::type_id::create("m_apb_cov", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    if (m_apb_agt == null || m_apb_agt.m_mon == null) begin
      `uvm_fatal("APBRX_ENV", "APB agent/monitor is null, cannot connect analysis ports.")
    end

    m_apb_agt.m_mon.ap.connect(m_apb_sb.apb_fifo.analysis_export);
    m_apb_agt.m_mon.ap.connect(m_apb_cov.analysis_export);
  endfunction

endclass : apbrx_env_c