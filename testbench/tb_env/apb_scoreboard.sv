class apb_scoreboard_c extends uvm_scoreboard;
  `uvm_component_utils(apb_scoreboard_c)

  uvm_tlm_analysis_fifo #(apb_bus_trans_c) apb_fifo;

  enable_cfg_c en_cfg;

  localparam bit [15:0] REG_ADDR_KEY  = 16'h7267;
  localparam bit [15:0] KEY_EN        = 16'h656E;
  localparam bit [15:0] RESET_DEFAULT = 16'h0000;

  bit        seen_init_read;
  bit [15:0] exp_reg_val;

  int unsigned total_cnt;
  int unsigned match_cnt;
  int unsigned mismatch_cnt;

  function new(string name = "apb_scoreboard_c", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    apb_fifo = new("apb_fifo", this);

    if (!uvm_config_db#(enable_cfg_c)::get(this, "", "cfg_handle", en_cfg)) begin
      `uvm_fatal("APB_SCB", "Unable to get cfg_handle (enable_cfg_c) from uvm_config_db")
    end

    seen_init_read = 1'b0;
    exp_reg_val    = RESET_DEFAULT;

    total_cnt    = 0;
    match_cnt    = 0;
    mismatch_cnt = 0;
  endfunction

  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);
    process_reg_check();
  endtask

  virtual task process_reg_check();
    apb_bus_trans_c tr;

    forever begin
      apb_fifo.get(tr);

      if (tr == null) begin
        `uvm_warning("APB_SCB", "Got null transaction, skip")
        continue;
      end

      total_cnt++;

      `uvm_info("APB_SCB", $sformatf("Got APB trans: %s", tr.convert2string()), UVM_LOW)

      if (tr.paddr != REG_ADDR_KEY) begin
        match_cnt++;
        `uvm_warning("APB_SCB",
          $sformatf("Non-key paddr=0x%04h observed -> ignore checks (key=0x%04h)",
                    tr.paddr, REG_ADDR_KEY))
      end
      else begin
        case (tr.cmd)

          apb_bus_trans_c::T_INIT: begin
            if (seen_init_read) begin
              mismatch_cnt++;
              `uvm_error("APB_SCB", "T_INIT observed more than once")
            end
            else begin
              seen_init_read = 1'b1;

              if (tr.pwrite !== 1'b0) begin
                mismatch_cnt++;
                `uvm_error("APB_SCB", "T_INIT must be READ (pwrite=0)")
              end
              else if (tr.prdata !== RESET_DEFAULT) begin
                mismatch_cnt++;
                `uvm_error("APB_SCB",
                  $sformatf("Reset default mismatch: prdata=0x%04h expected=0x%04h",
                            tr.prdata, RESET_DEFAULT))
              end
              else begin
                match_cnt++;
                exp_reg_val = tr.prdata;
              end
            end
          end

          apb_bus_trans_c::T_WRITE: begin
            if (tr.pwrite !== 1'b1) begin
              mismatch_cnt++;
              `uvm_error("APB_SCB", "T_WRITE must have pwrite=1")
            end
            else begin
              exp_reg_val = tr.pwdata;

              if (tr.pwdata == KEY_EN) begin
                en_cfg.conv_en_flag = 1'b1;
                `uvm_info("APB_SCB",
                  $sformatf("conv_en_flag set by write: 0x%04h", tr.pwdata),
                  UVM_LOW)
              end

              match_cnt++;
            end
          end

          apb_bus_trans_c::T_READ: begin
            if (tr.pwrite !== 1'b0) begin
              mismatch_cnt++;
              `uvm_error("APB_SCB", "T_READ must have pwrite=0")
            end
            else if (tr.prdata !== exp_reg_val) begin
              mismatch_cnt++;
              `uvm_error("APB_SCB",
                $sformatf("Readback mismatch: prdata=0x%04h expected=0x%04h",
                          tr.prdata, exp_reg_val))
            end
            else begin
              match_cnt++;
            end
          end

          default: begin
            `uvm_warning("APB_SCB", $sformatf("Unknown cmd=%0d", tr.cmd))
          end
        endcase
      end

      if (tr.last) begin
        `uvm_info("APB_SCB",
          $sformatf("LAST observed. TOTAL=%0d MATCH=%0d MISMATCH=%0d conv_en_flag=%0b",
                    total_cnt, match_cnt, mismatch_cnt, en_cfg.conv_en_flag),
          UVM_LOW)
        break;
      end
    end
  endtask

  function string convert2string();
    string s;
    real match_pct;

    if (total_cnt == 0) match_pct = 0.0;
    else                match_pct = 100.0 * match_cnt / total_cnt;

    s = "\n============================================================\n";
    s = {s, get_full_name(), " Scoreboard Report\n"};
    s = {s, "============================================================\n\n"};
    s = {s, "APB Transaction Summary\n"};
    s = {s, "------------------------------------------------------------\n"};
    s = {s, $sformatf("Total     : %0d\n", total_cnt)};
    s = {s, $sformatf("Match     : %0d(%0.2f%%)\n", match_cnt, match_pct)};
    s = {s, $sformatf("MisMatch  : %0d\n", mismatch_cnt)};
    s = {s, "------------------------------------------------------------\n\n"};
    return s;
  endfunction

endclass : apb_scoreboard_c