/******************************************************************************
 * File Name  : apb_agent.sv
 * Class Name : apb_agent_c
 * Function   : APB agent = sequencer + driver + monitor
 * Notes      :
 *  - Instantiate uvm_sequencer#(apb_bus_trans_c), apb_driver_c, apb_monitor_c
 *  - In connect_phase: connect sequencer.seq_item_export -> driver.seq_item_port
 ******************************************************************************/

// Optional: if your environment compiles files standalone
//`include "uvm_macros.svh"
//import uvm_pkg::*;

///////////////////////////////////////////////////////////////////////////////
// (Optional) Dedicated APB sequencer type
// - This is simply a typed wrapper of uvm_sequencer for readability.
// - If you already have your own apb_sequencer_c, you can remove this section.
///////////////////////////////////////////////////////////////////////////////
class apb_sequencer_c extends uvm_sequencer #(apb_bus_trans_c);
  `uvm_component_utils(apb_sequencer_c)

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

endclass : apb_sequencer_c


///////////////////////////////////////////////////////////////////////////////
// APB Agent
///////////////////////////////////////////////////////////////////////////////
class apb_agent_c extends uvm_agent;
  `uvm_component_utils(apb_agent_c)

  // Components in agent
  apb_sequencer_c  m_sqr;
  apb_driver_c     m_drv;
  apb_monitor_c    m_mon;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Active agent => build sequencer/driver; Passive agent => only monitor
    if (is_active == UVM_ACTIVE) begin
      m_sqr = apb_sequencer_c::type_id::create("m_sqr", this);
      m_drv = apb_driver_c   ::type_id::create("m_drv", this);
    end

    // Monitor is always created (both active/passive)
    m_mon = apb_monitor_c::type_id::create("m_mon", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Bind sequencer export to driver port
    if (is_active == UVM_ACTIVE) begin
      m_drv.seq_item_port.connect(m_sqr.seq_item_export);
    end
  endfunction

endclass : apb_agent_c