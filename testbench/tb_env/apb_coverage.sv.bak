class apb_coverage_c extends uvm_subscriber #(apb_bus_trans_c);
  `uvm_component_utils(apb_coverage_c)

  covergroup apb_cg with function sample(bit pwrite_s, bit [15:0] prdata_s);
    option.per_instance = 1;
    option.goal         = 100;

    pwrite_cp : coverpoint pwrite_s {
      bins READ  = {1'b0};
      bins WRITE = {1'b1};
    }

    prdata_cp : coverpoint prdata_s iff (!pwrite_s) {
      bins key_en = {16'h656E};
      bins key_5A = {16'h55AA};
      bins key_A5 = {16'hAA55};
      bins key_0  = {16'h0000};
    }
  endgroup : apb_cg

  function new(string name = "apb_coverage_c", uvm_component parent = null);
    super.new(name, parent);
    apb_cg = new();
  endfunction

  virtual function void write(apb_bus_trans_c t);
    if (t == null) begin
      `uvm_warning("APB_COV", "Received null transaction, skip sampling")
      return;
    end

    apb_cg.sample(t.pwrite, t.prdata);

    `uvm_info("APB_COV",
              $sformatf("Sample coverage with: pwrite=%0b prdata=0x%04h (last=%0b idx=%0d)",
                        t.pwrite, t.prdata, t.last, t.index),
              UVM_LOW)
  endfunction

endclass : apb_coverage_c