class rx_driver_c extends uvm_driver #(rx_req_trans_c);
  `uvm_component_utils(rx_driver_c)

  rx_req_trans_c m_req;
  virtual rx_intf vif;
  enable_cfg_c en_cfg;

  function new(string name = "rx_driver_c", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual rx_intf)::get(this, "", "rx_vif", vif)) begin
      `uvm_fatal("DRV_RX", "Unable to get rx_vif from uvm_config_db")
    end

    if (!uvm_config_db#(enable_cfg_c)::get(this, "", "cfg_handle", en_cfg)) begin
      `uvm_fatal("DRV_RX", "Unable to get cfg_handle (enable_cfg_c) from uvm_config_db")
    end
  endfunction

  virtual task reset_phase(uvm_phase phase);
    super.reset_phase(phase);
    vif.initialize();
    `uvm_info("DRV_RX", "reset_phase: vif.initialize() done", UVM_LOW)
  endtask

  virtual task main_phase(uvm_phase phase);
    super.main_phase(phase);

    vif.wait_reset();
    vif.wait_init_done();

    `uvm_info("DRV_RX", "main_phase: reset observed + init_done=1", UVM_LOW)

    if (!en_cfg.conv_en_flag) begin
      `uvm_info("DRV_RX", "Waiting APB to enable conv_en_flag ...", UVM_LOW)
    end

    forever begin
      @(posedge vif.clk);

      if (!en_cfg.conv_en_flag) begin
        continue;
      end

      `uvm_info("DRV_RX", "conv_en_flag=1 -> start RX driving", UVM_LOW)
      break;
    end

    forever begin
      seq_item_port.get_next_item(m_req);

      if (m_req == null) begin
        `uvm_error("DRV_RX", "m_req is null")
        seq_item_port.item_done();
        continue;
      end

      case (m_req.cmd)
        rx_req_trans_c::T_DATA: begin
          int unsigned n = (m_req.repeat_cycles == 0) ? 1 : m_req.repeat_cycles;
          repeat (n) begin
            vif.rxdv <= 1'b1;
            vif.rxd  <= m_req.rxd;
            @(posedge vif.clk);
          end
        end

        rx_req_trans_c::T_IFG,
        rx_req_trans_c::T_FRAME_END: begin
          int unsigned n = (m_req.repeat_cycles == 0) ? 1 : m_req.repeat_cycles;
          repeat (n) begin
            vif.rxdv <= 1'b0;
            vif.rxd  <= 8'h00;
            @(posedge vif.clk);
          end
        end

        default: begin
          vif.rxdv <= 1'b0;
          vif.rxd  <= 8'h00;
          @(posedge vif.clk);
        end
      endcase

      seq_item_port.item_done();

      `uvm_info("DRV_RX",
                $sformatf("Drive: %s", m_req.convert2string()),
                UVM_LOW)

      if (m_req.last) begin
        `uvm_info("DRV_RX", "Last RX transaction observed -> exit main loop", UVM_LOW)
        break;
      end
    end
  endtask

endclass : rx_driver_c