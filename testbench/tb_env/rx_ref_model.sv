/***************************************************************************
  * Design Name     : RX Reference Model (HW1)
  * Function        : Predict 32-bit output words from 8-bit RXD stream
  * File Name       : testbench/tb_env/rx_ref_model.sv
  ***************************************************************************/

class rx_ref_model_c extends uvm_component;
  `uvm_component_utils(rx_ref_model_c)

  logic [7:0] rxd_captured [4] = '{default:'0};

  function new(string name = "", uvm_component parent);
    super.new(name, parent);
  endfunction

  // ------------------------------------------------------------
  // predict():
  //   src_in      : input transaction from input monitor (byte stream)
  //   exp_out     : output transaction (word stream); may be null if not ready
  //   flag_4bytes : pulse when a full 4-byte word boundary generated
  //
  // ------------------------------------------------------------
  task predict(input  rx_req_trans_c src_in,
               output rx_rsp_trans_c exp_out,
               inout  bit           flag_4bytes);

    // static to keep value across calls
    static int word_index   = 0;
    static int byte_pos     = 0;
    static int total_bytes  = 0;

    // default outputs
    exp_out     = null;
    flag_4bytes = 0;

    if (!(src_in.conv_en && src_in.rxdv)) begin
      return;
    end

    if ((src_in.index == 0) && (byte_pos == 0)) begin
      total_bytes = 0;
      word_index  = 0;
      rxd_captured = '{default:'0};
    end

    // collect byte
    if (byte_pos < 4) begin
      rxd_captured[byte_pos] = src_in.rxd;
      byte_pos++;
      total_bytes++;
    end

    if ((byte_pos == 4) || (src_in.last)) begin
      exp_out = rx_rsp_trans_c::type_id::create("exp_out", this);

      exp_out.valid_out = 1'b1;

      exp_out.byte_cnt  = total_bytes;

      exp_out.index     = word_index;

      // last word indication
      exp_out.last      = src_in.last ? 1'b1 : 1'b0;

      // Pack bytes into 32-bit word (little-endian):
      // first byte -> [7:0], second -> [15:8], ...
      exp_out.data_out  = {rxd_captured[3], rxd_captured[2], rxd_captured[1], rxd_captured[0]};

      `uvm_info("RX_REF",
                $sformatf("PRED word#[%0d] data_out=0x%08h byte_cnt(total)=%0d last=%0b",
                          exp_out.index, exp_out.data_out, exp_out.byte_cnt, exp_out.last),
                UVM_MEDIUM)

      word_index++;

      // boundary flag pulse
      if (byte_pos == 4) flag_4bytes = 1;

      // reset collector for next word
      byte_pos = 0;
      rxd_captured = '{default:'0};
    end

  endtask

endclass