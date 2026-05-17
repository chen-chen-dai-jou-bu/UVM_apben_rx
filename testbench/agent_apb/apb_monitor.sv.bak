class apb_monitor_c extends uvm_monitor;
  `uvm_component_utils(apb_monitor_c)

  virtual apb_intf vif;
  uvm_analysis_port #(apb_bus_trans_c) ap;

  bit first_read_after_reset_done;

  int unsigned obs_index;
  int          exp_packet_length;
  int          exp_batch_id;
  bit          has_exp_len;

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    ap = new("ap", this);

    if (!uvm_config_db#(virtual apb_intf)::get(this, "", "apb_vif", vif)) begin
      `uvm_error("MON_APB", "Unable to get apb_vif from config_db")
    end

    has_exp_len = uvm_config_db#(int)::get(this, "", "apb_packet_length", exp_packet_length);
    if (!uvm_config_db#(int)::get(this, "", "apb_batch_id", exp_batch_id)) begin
      exp_batch_id = 0;
    end
  endfunction

  virtual task reset_phase(uvm_phase phase);
    super.reset_phase(phase);
    first_read_after_reset_done = 1'b0;
    obs_index = 0;
  endtask

  virtual task main_phase(uvm_phase phase);
    super.main_phase(phase);

    vif.wait_reset();
    vif.wait_init_done();

    forever begin
      @(posedge vif.clk);

      // Access phase complete
      if ((vif.penable === 1'b1) && (vif.pready === 1'b1)) begin
        apb_bus_trans_c tr;
        tr = apb_bus_trans_c::type_id::create("apb_mon_tr", this);

        tr.psel    = vif.psel;
        tr.paddr   = vif.paddr;
        tr.penable = vif.penable;
        tr.pwrite  = vif.pwrite;
        tr.pwdata  = vif.pwdata;
        tr.pstrb   = vif.pstrb;
        tr.pready  = vif.pready;
        tr.prdata  = vif.prdata;

        tr.index    = obs_index;
        tr.batch_id = exp_batch_id;

        if (has_exp_len) begin
          tr.packet_length = exp_packet_length;
          tr.last          = (obs_index == (exp_packet_length - 1));
        end
        else begin
          tr.packet_length = 0;
          tr.last          = 1'b0;
        end

        obs_index++;

        // cmd reconstruction
        if ((tr.paddr == 16'h7267) && (tr.pwrite == 1'b0)) begin
          if (!first_read_after_reset_done) begin
            tr.cmd = apb_bus_trans_c::T_INIT;
            first_read_after_reset_done = 1'b1;
          end
          else begin
            tr.cmd = apb_bus_trans_c::T_READ;
          end
        end
        else if ((tr.paddr == 16'h7267) && (tr.pwrite == 1'b1)) begin
          tr.cmd = apb_bus_trans_c::T_WRITE;
        end
        else begin
          tr.cmd = (tr.pwrite) ? apb_bus_trans_c::T_WRITE : apb_bus_trans_c::T_READ;
        end

        ap.write(tr);

        `uvm_info("MON_APB",
                  $sformatf("Sample APB: %s", tr.convert2string()),
                  UVM_LOW)
      end
    end
  endtask

endclass : apb_monitor_c