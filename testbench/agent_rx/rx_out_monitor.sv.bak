/***************************************************************************
  * Design Name     : Output Monitor for RX Engine (HW2)
  * Function        : Capture RX output signals and Broadcast
  * File Name       : testbench/agent_rx/rx_out_monitor.sv
  ***************************************************************************/

// ============================================================
// RX Output Monitor
// ============================================================
class rx_out_monitor_c extends uvm_monitor;
  `uvm_component_utils(rx_out_monitor_c)

  virtual rx_intf vif;
  uvm_analysis_port#(rx_rsp_trans_c) m_ap;

  // Shared config
  enable_cfg_c en_cfg;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual rx_intf)::get(this, "", "rx_vif", vif)) begin
      `uvm_fatal("RX_oMON", "Failed to get rx_vif from config_db")
    end

    // HW2: cfg_handle (set in test)
    if (!uvm_config_db#(enable_cfg_c)::get(this, "", "cfg_handle", en_cfg)) begin
      `uvm_fatal("RX_oMON", "Failed to get cfg_handle (enable_cfg_c) from config_db")
    end

    m_ap = new("m_ap", this);
  endfunction

  // HW2 style reset_phase
  virtual task reset_phase(uvm_phase phase);
    super.reset_phase(phase);
    if (vif != null) begin
      vif.initialize();
      `uvm_info("RX_oMON", "reset_phase: vif.initialize() done", UVM_LOW)
    end
  endtask

  // HW2: run_phase -> main_phase
  virtual task main_phase(uvm_phase phase);
    int index;
    index = 0;

    // HW2 sync
    vif.wait_reset();
    vif.wait_init_done();

    `uvm_info("RX_oMON", "main_phase: reset observed + init_done=1", UVM_LOW)

    forever begin
      @(posedge vif.clk);

      // --------------------------------------------------------
      // Replace vif.conv_en with en_cfg.conv_en_flag
      // Only sample output when output valid AND enabled flag is set
      // --------------------------------------------------------
      if (vif.valid_out && en_cfg.conv_en_flag) begin
        rx_rsp_trans_c tr;

        tr = rx_rsp_trans_c::type_id::create("tr", this);

        tr.valid_out = vif.valid_out;
        tr.data_out  = vif.data_out;
        tr.byte_cnt  = vif.byte_cnt;
        tr.last      = vif.last;    // make sure last is captured
        tr.index     = index;

        `uvm_info("RX_oMON",
                  $sformatf("DUT out#[%0d]: data_out=0x%08h valid_out=%0b byte_cnt=%0d last=%0b",
                            tr.index, tr.data_out, tr.valid_out, tr.byte_cnt, tr.last),
                  UVM_LOW)

        m_ap.write(tr);
        index++;
      end
    end
  endtask

endclass : rx_out_monitor_c