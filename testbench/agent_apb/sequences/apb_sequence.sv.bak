/******************************************************************************
 * File Name  : apb_sequence.sv
 * Class Name : apb_sequence_c + derived sequences
 * Function   : Generate APB traffic for HW2
 *
 * IMPORTANT:
 *  - Derived sequences MUST be declared before apb_sequence_c (MASTER),
 *    otherwise compiler may not recognize types.
 ******************************************************************************/

//------------------------------------------------------------------------------
// 1) Reset Default Value: Read @0x7267 expect 0x0000
//------------------------------------------------------------------------------
class apb_reset_default_seq_c extends uvm_sequence #(apb_bus_trans_c);
  `uvm_object_utils(apb_reset_default_seq_c)

  apb_bus_trans_c m_req;

  function new(string name = "apb_reset_default_seq_c");
    super.new(name);
  endfunction

  virtual task body();
    bit [15:0] exp;

    `uvm_info(get_type_name(), "Run: Reset Default Value (READ @0x7267 expect 0)", UVM_MEDIUM)

    m_req = apb_bus_trans_c::type_id::create("m_req");

    m_req.cmd     = apb_bus_trans_c::T_READ;
    m_req.paddr   = 16'h7267;
    m_req.psel    = 1'b1;
    m_req.pwrite  = 1'b0;
    m_req.penable = 1'b0;
    m_req.pstrb   = 2'b11;
    m_req.pwdata  = '0;

    start_item(m_req);
    finish_item(m_req);

    exp = 16'h0000;
    if (m_req.prdata !== exp) begin
      `uvm_error(get_type_name(),
        $sformatf("Reset default mismatch: READ[0x%04h]=0x%04h, expect=0x%04h",
                  m_req.paddr, m_req.prdata, exp))
    end
    else begin
      `uvm_info(get_type_name(),
        $sformatf("Reset default OK: READ[0x%04h]=0x%04h", m_req.paddr, m_req.prdata),
        UVM_MEDIUM)
    end
  endtask

endclass : apb_reset_default_seq_c


//------------------------------------------------------------------------------
// 2) Toggle Every Bit: write 55AA/read, write AA55/read
//------------------------------------------------------------------------------
class apb_toggle_rw_seq_c extends uvm_sequence #(apb_bus_trans_c);
  `uvm_object_utils(apb_toggle_rw_seq_c)

  apb_bus_trans_c m_req;

  function new(string name = "apb_toggle_rw_seq_c");
    super.new(name);
  endfunction

  virtual task body();
    bit [15:0] patterns [2];
    int i;

    patterns[0] = 16'h55AA;
    patterns[1] = 16'hAA55;

    `uvm_info(get_type_name(), "Run: Toggle RW verify (WRITE->READ, 0x55AA/0xAA55)", UVM_MEDIUM)

    for (i = 0; i < 2; i++) begin
      // WRITE
      m_req = apb_bus_trans_c::type_id::create($sformatf("m_req_wr_%0d", i));

      m_req.cmd     = apb_bus_trans_c::T_WRITE;
      m_req.paddr   = 16'h7267;
      m_req.psel    = 1'b1;
      m_req.pwrite  = 1'b1;
      m_req.penable = 1'b0;
      m_req.pwdata  = patterns[i];
      m_req.pstrb   = 2'b11;

      start_item(m_req);
      finish_item(m_req);

      // READ + VERIFY
      m_req = apb_bus_trans_c::type_id::create($sformatf("m_req_rd_%0d", i));

      m_req.cmd     = apb_bus_trans_c::T_READ;
      m_req.paddr   = 16'h7267;
      m_req.psel    = 1'b1;
      m_req.pwrite  = 1'b0;
      m_req.penable = 1'b0;
      m_req.pwdata  = '0;
      m_req.pstrb   = 2'b11;

      start_item(m_req);
      finish_item(m_req);

      if (m_req.prdata !== patterns[i]) begin
        `uvm_error(get_type_name(),
          $sformatf("RW verify FAIL: addr=0x%04h read=0x%04h expect=0x%04h",
                    m_req.paddr, m_req.prdata, patterns[i]))
      end
      else begin
        `uvm_info(get_type_name(),
          $sformatf("RW verify OK: addr=0x%04h read=0x%04h", m_req.paddr, m_req.prdata),
          UVM_MEDIUM)
      end
    end
  endtask

endclass : apb_toggle_rw_seq_c


//------------------------------------------------------------------------------
// 3) Enable conv_en: write 656E then read back verify
//------------------------------------------------------------------------------
class apb_set_conv_en_seq_c extends uvm_sequence #(apb_bus_trans_c);
  `uvm_object_utils(apb_set_conv_en_seq_c)

  apb_bus_trans_c m_req;

  function new(string name = "apb_set_conv_en_seq_c");
    super.new(name);
  endfunction

  virtual task body();
    bit [15:0] exp;

    `uvm_info(get_type_name(), "Run: Set conv_en (WRITE 16'h656E then READ verify)", UVM_MEDIUM)

    // WRITE 0x656E
    m_req = apb_bus_trans_c::type_id::create("m_req_write_en");

    m_req.cmd     = apb_bus_trans_c::T_WRITE;
    m_req.paddr   = 16'h7267;
    m_req.psel    = 1'b1;
    m_req.pwrite  = 1'b1;
    m_req.penable = 1'b0;
    m_req.pwdata  = 16'h656E;
    m_req.pstrb   = 2'b11;

    start_item(m_req);
    finish_item(m_req);

    // READ back
    m_req = apb_bus_trans_c::type_id::create("m_req_read_en");

    m_req.cmd     = apb_bus_trans_c::T_READ;
    m_req.paddr   = 16'h7267;
    m_req.psel    = 1'b1;
    m_req.pwrite  = 1'b0;
    m_req.penable = 1'b0;
    m_req.pwdata  = '0;
    m_req.pstrb   = 2'b11;

    start_item(m_req);
    finish_item(m_req);

    exp = 16'h656E;
    if (m_req.prdata !== exp) begin
      `uvm_error(get_type_name(),
        $sformatf("conv_en verify FAIL: READ[0x%04h]=0x%04h expect=0x%04h",
                  m_req.paddr, m_req.prdata, exp))
    end
    else begin
      `uvm_info(get_type_name(),
        $sformatf("conv_en verify OK: READ[0x%04h]=0x%04h", m_req.paddr, m_req.prdata),
        UVM_MEDIUM)
    end
  endtask

endclass : apb_set_conv_en_seq_c


//------------------------------------------------------------------------------
// MASTER APB Sequence
//------------------------------------------------------------------------------
class apb_sequence_c extends uvm_sequence #(apb_bus_trans_c);
  `uvm_object_utils(apb_sequence_c)

  function new(string name = "apb_sequence_c");
    super.new(name);
  endfunction

  virtual task body();
    apb_reset_default_seq_c s_init;
    apb_toggle_rw_seq_c     s_toggle;
    apb_set_conv_en_seq_c   s_en;

    `uvm_info(get_type_name(), "Run: apb_sequence_c (MASTER) start", UVM_MEDIUM)

    s_init   = apb_reset_default_seq_c::type_id::create("s_init");
    s_toggle = apb_toggle_rw_seq_c    ::type_id::create("s_toggle");
    s_en     = apb_set_conv_en_seq_c  ::type_id::create("s_en");

    // Note
    s_init.start(m_sequencer);
    s_toggle.start(m_sequencer);
    s_en.start(m_sequencer);

    `uvm_info(get_type_name(), "Run: apb_sequence_c (MASTER) done", UVM_MEDIUM)
  endtask

endclass : apb_sequence_c