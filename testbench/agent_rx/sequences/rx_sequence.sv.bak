/*********************************************************************************
 * File Name  : rx_sequence.sv
 * Class Name : rx_sequence_c
 * Function   :
 *   - Base RX sequence
 *   - Move original "step1 enable conv_en" into a dedicated task: send_enable_cmd()
 *   - body() calls send_enable_cmd() first, then generates DATA and IFG transactions
 *
 * Notes:
 *   - This is the base class for HW2 override approach (#2)
 *   - rx_no_enable_seq_c will override send_enable_cmd() with empty body
 *********************************************************************************/

class rx_sequence_c extends uvm_sequence #(rx_req_trans_c);
  `uvm_object_utils(rx_sequence_c)

  // Transaction object to hold item data
  rx_req_trans_c     m_req;

  // Payload object (new to HW1)
  rx_payload_body_c  m_payload;

  function new(string name = "");
    super.new(name);
  endfunction

  // ------------------------------------------------------------
  // Step1: dedicated task for "enable conv_en command"
  //  - Default behavior (HW1-like): send a control transaction to raise conv_en
  //  - HW2: can be overridden by derived class to disable it
  // ------------------------------------------------------------
  virtual task send_enable_cmd();
    // Create a control transaction (keep your original style: use T_FRAME_END as control)
    m_req = rx_req_trans_c::type_id::create("m_req_enable");

    m_req.cmd           = rx_req_trans_c::T_FRAME_END; // used as "control" purpose in your HW1 code
    m_req.repeat_cycles = 1;
    m_req.conv_en       = 1'b1;
    m_req.rxdv          = 1'b0;
    m_req.rxd           = 8'h00;
    m_req.index         = 0;

    start_item(m_req);
    finish_item(m_req);

    `uvm_info("SEQ_RX", "send_enable_cmd(): sent enable-like control transaction", UVM_LOW)
  endtask : send_enable_cmd

  // ------------------------------------------------------------
  // Main sequence body
  // ------------------------------------------------------------
  virtual task body();
    int byte_index;

    // ============================================================
    // 1) Step1: enable (now via dedicated task for override)
    // ============================================================
    send_enable_cmd();

    // ============================================================
    // 2) Step2: generate data transactions from payload
    // ============================================================
    m_payload = rx_payload_body_c::type_id::create("m_payload");

    if (!m_payload.randomize()) begin
      `uvm_error("SEQ_RX", "RXD Payload Randomization Failed")
      return;
    end
    else begin
      `uvm_info("SEQ_RX",
                $sformatf("Total %0d Bytes Data Generated", m_payload.rxd_payload.size()),
                UVM_MEDIUM)
    end

    byte_index = 0;

    foreach (m_payload.rxd_payload[i]) begin
      m_req = rx_req_trans_c::type_id::create($sformatf("m_req_%0d", byte_index));

      m_req.cmd           = rx_req_trans_c::T_DATA;
      m_req.repeat_cycles = 1;
      m_req.conv_en       = 1'b1;     // HW2 might not control DUT directly, but keep legacy field as 1
      m_req.rxdv          = 1'b1;
      m_req.rxd           = m_payload.rxd_payload[i];
      m_req.index         = byte_index;

      byte_index++;

      start_item(m_req);
      finish_item(m_req);
    end

    // ============================================================
    // 3) Step3: IFG / End (de-assert RXDV)
    // ============================================================
    m_req = rx_req_trans_c::type_id::create("m_req_ifg");

    m_req.cmd           = rx_req_trans_c::T_IFG;
    m_req.repeat_cycles = 10;
    m_req.conv_en       = 1'b1;
    m_req.rxdv          = 1'b0;
    m_req.rxd           = 8'h00;
    m_req.index         = 0;

    start_item(m_req);
    finish_item(m_req);

  endtask : body

endclass : rx_sequence_c