/*************************************************************************** 
  * Design Name     : Input/Output Monitor for RX Engine (HW2)
  * Function        :
  *   - rx_in_monitor_c : Capture RX input signals and broadcast rx_req_trans_c
  *   - rx_out_monitor_c: Capture RX output signals and broadcast rx_rsp_trans_c
  *
  * HW2 Changes (per slide #14/#15):
  *   - Declare enable_cfg_c handle (en_cfg)
  *   - build_phase: get cfg_handle from uvm_config_db
  *   - Add reset_phase: vif.initialize()
  *   - Change run_phase -> main_phase:
  *       wait_reset() + wait_init_done()
  *   - Replace vif.conv_en usage with en_cfg.conv_en_flag
  *
  * File Name       : testbench/agent_rx/rx_in_monitor.sv
  ***************************************************************************/


// ============================================================
// RX Input Monitor
// ============================================================
class rx_in_monitor_c extends uvm_monitor;
  `uvm_component_utils(rx_in_monitor_c)

  virtual rx_intf vif;
  uvm_analysis_port#(rx_req_trans_c) m_ap;

  // Shared config
  enable_cfg_c en_cfg;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual rx_intf)::get(this, "", "rx_vif", vif)) begin
      `uvm_fatal("iMON_RX", "Failed to get rx_vif from config_db")
    end

    // HW2: cfg_handle (set in test)
    if (!uvm_config_db#(enable_cfg_c)::get(this, "", "cfg_handle", en_cfg)) begin
      `uvm_fatal("iMON_RX", "Failed to get cfg_handle (enable_cfg_c) from config_db")
    end

    m_ap = new("m_ap", this);
  endfunction

  // HW2 style reset_phase (same idea as driver)
  virtual task reset_phase(uvm_phase phase);
    super.reset_phase(phase);
    if (vif != null) begin
      vif.initialize();
      `uvm_info("iMON_RX", "reset_phase: vif.initialize() done", UVM_LOW)
    end
  endtask

  // HW2: run_phase -> main_phase
  virtual task main_phase(uvm_phase phase);
    rx_req_trans_c tr_cur;
    rx_req_trans_c tr_prev;

    bit prev_rxdv;
    bit prev_conv_en_flag;
    int unsigned byte_index;

    prev_rxdv         = 1'b0;
    prev_conv_en_flag = 1'b0;
    byte_index        = 0;
    tr_prev           = null;

    // HW2 sync (follow rx_intf tasks)
    vif.wait_reset();
    vif.wait_init_done();

    `uvm_info("iMON_RX", "main_phase: reset observed + init_done=1", UVM_LOW)

    forever begin
      @(posedge vif.clk);

      // --------------------------------------------------------
      // Replace vif.conv_en with en_cfg.conv_en_flag
      // If conv_en_flag 1->0, flush last transaction (frame end)
      // --------------------------------------------------------
      if (prev_conv_en_flag && !en_cfg.conv_en_flag) begin
        if (tr_prev != null) begin
          tr_prev.last = 1'b1;
          `uvm_info("iMON_RX",
                    $sformatf("FLUSH by conv_en_flag deassert (LAST byte): %s",
                              tr_prev.convert2string()),
                    UVM_LOW)
          m_ap.write(tr_prev);
          tr_prev = null;
        end
        prev_rxdv         = vif.rxdv;
        prev_conv_en_flag = en_cfg.conv_en_flag;
        continue;
      end

      // --------------------------------------------------------
      // Normal monitor only when conv_en_flag==1
      // --------------------------------------------------------
      if (en_cfg.conv_en_flag) begin

        if (vif.rxdv) begin
          tr_cur = rx_req_trans_c::type_id::create("tr_cur", this);

          // NOTE: HW2 no vif.conv_en, but we can still fill field if txn has it
          // If your rx_req_trans_c still contains conv_en, set it to 1 when enabled.
          tr_cur.conv_en = 1'b1;

          tr_cur.rxdv    = vif.rxdv;
          tr_cur.rxd     = vif.rxd;

          tr_cur.cmd     = rx_req_trans_c::T_DATA;
          tr_cur.index   = byte_index;
          byte_index++;

          tr_cur.last    = 1'b0;

          // Send previous one first (sure it is not last)
          if (tr_prev != null) begin
            `uvm_info("iMON_RX",
                      $sformatf("SEND (not-last): %s", tr_prev.convert2string()),
                      UVM_LOW)
            m_ap.write(tr_prev);
          end

          tr_prev = tr_cur;
        end
        else begin
          // RXDV falling edge: previous byte is the last byte
          if (prev_rxdv && (tr_prev != null)) begin
            tr_prev.last = 1'b1;

            `uvm_info("iMON_RX",
                      $sformatf("SEND (LAST byte): %s", tr_prev.convert2string()),
                      UVM_LOW)

            m_ap.write(tr_prev);
            tr_prev = null;
          end
        end

        prev_rxdv = vif.rxdv;
      end
      else begin
        // conv_en_flag==0: update states only
        prev_rxdv = vif.rxdv;
      end

      prev_conv_en_flag = en_cfg.conv_en_flag;
    end
  endtask

endclass : rx_in_monitor_c