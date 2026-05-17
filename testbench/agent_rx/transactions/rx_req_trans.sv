class rx_req_trans_c extends packet_base_trans_c;

    function new(string name = "");
        super.new(name);
    endfunction

    // ============================================================
    // Data Declaration according to RX_ENG input interface
    //   - conv_en : enable (active high)
    //   - rxdv    : receive data valid (active high)
    //   - rxd     : 8-bit input data
    // ============================================================
    rand bit        conv_en;
    rand bit        rxdv;
    rand bit [7:0]  rxd;

    // ============================================================
    // Flow Control Flag (reflect new DUT input behavior)
    // ============================================================
    typedef enum {T_DATA, T_FRAME_END, T_IFG} cmd_t;

    rand cmd_t cmd;

    // repeat_cycles
    rand int unsigned repeat_cycles;

    // ------------------------------------------------------------
    // convert2string(): show all input signals + flow control
    // ------------------------------------------------------------
    virtual function string convert2string();
        string s;
        s = super.convert2string();
        s = {s,
             $sformatf(" cmd=%s repeat_cycles=%0d | conv_en=%0b rxdv=%0b rxd=0x%02h",
                       cmd.name(), repeat_cycles, conv_en, rxdv, rxd)};
        return s;
    endfunction

    // ------------------------------------------------------------
    // Factory registration + field automation
    // ------------------------------------------------------------
    `uvm_object_utils_begin(rx_req_trans_c)
        `uvm_field_int(conv_en,       UVM_DEFAULT)
        `uvm_field_int(rxdv,          UVM_DEFAULT)
        `uvm_field_int(rxd,           UVM_DEFAULT)
        `uvm_field_enum(cmd_t, cmd,   UVM_DEFAULT)
        `uvm_field_int(repeat_cycles, UVM_DEFAULT)
    `uvm_object_utils_end

endclass