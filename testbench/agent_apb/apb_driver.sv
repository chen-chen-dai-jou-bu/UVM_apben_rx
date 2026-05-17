class apb_driver_c extends uvm_driver #(apb_bus_trans_c);
  `uvm_component_utils(apb_driver_c)

  apb_bus_trans_c m_req;
  virtual apb_intf vif;

  function new(string name = "apb_driver_c", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(virtual apb_intf)::get(this, "", "apb_vif", vif)) begin
      `uvm_fatal("DRV_APB", "Unable to get apb_vif from uvm_config_db")
    end
  endfunction

  virtual task reset_phase(uvm_phase phase);
    super.reset_phase(phase);
    vif.initialize();
    `uvm_info("DRV_APB", "reset_phase: vif.initialize() done", UVM_LOW)
  endtask

  virtual task main_phase(uvm_phase phase);
    super.main_phase(phase);

    vif.wait_reset();
    vif.wait_init_done();

    `uvm_info("DRV_APB", "main_phase: start driving APB", UVM_LOW)

    forever begin
      seq_item_port.get_next_item(m_req);

      if (m_req == null) begin
        `uvm_error("DRV_APB", "Got null item")
        seq_item_port.item_done();
        continue;
      end

      drive_one_item(m_req);

      seq_item_port.item_done();

      `uvm_info("DRV_APB", $sformatf("Completed: %s", m_req.convert2string()), UVM_LOW)
    end
  endtask

  task drive_one_item(apb_bus_trans_c tr);
    // T1 Setup
    vif.psel    <= tr.psel;
    vif.paddr   <= tr.paddr;
    vif.pwrite  <= tr.pwrite;
    vif.pwdata  <= tr.pwdata;
    vif.pstrb   <= tr.pstrb;
    vif.penable <= 1'b0;
    tr.penable   = 1'b0;

    @(posedge vif.clk);

    // T2 Access
    vif.penable <= 1'b1;
    tr.penable   = 1'b1;

    @(posedge vif.clk);

    while (vif.pready !== 1'b1) begin
      @(posedge vif.clk);
    end

    tr.pready = vif.pready;
    tr.prdata = vif.prdata;

    // T3 Complete (return to idle)
    vif.psel    <= 1'b0;
    vif.penable <= 1'b0;
    vif.paddr   <= '0;
    vif.pwrite  <= 1'b0;
    vif.pwdata  <= '0;
    vif.pstrb   <= '0;

    @(posedge vif.clk);
  endtask

endclass : apb_driver_c