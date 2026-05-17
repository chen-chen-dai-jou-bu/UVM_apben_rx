/******************************************************************************
 * File Name  : apb_bus_trans.sv
 * Class Name : apb_bus_trans_c
 * Function   : APB bus transaction (request + response in one transaction)
 * Notes      :
 *  - Usually this file is included by your VIP package (rxeng_vip_pkg.sv).
 *  - Make sure uvm_pkg is imported and uvm_macros.svh is included BEFORE this file,
 *    or uncomment the import/include below if you compile this file standalone.
 ******************************************************************************/

// Uncomment if compiling this file standalone (NOT recommended if already in a package)
//`include "uvm_macros.svh"
//import uvm_pkg::*;

class apb_bus_trans_c extends packet_base_trans_c;

  //--------------------------------------------------------------------------
  // APB Command / Flow Control Flag
  //--------------------------------------------------------------------------
  typedef enum { T_INIT, T_WRITE, T_READ } cmd_t;
  rand cmd_t cmd;

  //--------------------------------------------------------------------------
  // APB Request Fields (TB -> DUT)
  //--------------------------------------------------------------------------
  rand bit        psel;     // device select (often needed by driver/monitor)
  rand bit [15:0] paddr;    // address
  rand bit        penable;  // access phase indicator
  rand bit        pwrite;   // 1=write, 0=read
  rand bit [15:0] pwdata;   // write data
  rand bit [1:0]  pstrb;    // byte strobe

  //--------------------------------------------------------------------------
  // APB Response Fields (DUT -> TB)
  //--------------------------------------------------------------------------
  bit             pready;   // ready/handshake
  bit [15:0]      prdata;   // read data

  //--------------------------------------------------------------------------
  // Constraints
  //--------------------------------------------------------------------------

  constraint addr_c {
    paddr inside {[16'h7000 : 16'h7FFF]};
  }

  constraint strobe_c {
    pstrb inside {2'b00, 2'b01, 2'b10, 2'b11};
  }

  //--------------------------------------------------------------------------
  // Constructor
  //--------------------------------------------------------------------------
  function new(string name = "apb_bus_trans_c");
    super.new(name);
    
    psel    = 1'b1;
    penable = 1'b0;
    pwrite  = 1'b0;
    paddr   = '0;
    pwdata  = '0;
    pstrb   = 2'b11;
    pready  = 1'b0;
    prdata  = '0;
    cmd     = T_INIT;
  endfunction

  //--------------------------------------------------------------------------
  // convert2string():
  //--------------------------------------------------------------------------
  virtual function string convert2string();
    string cmd_s;

    case (cmd)
      T_INIT  : cmd_s = "T_INIT";
      T_WRITE : cmd_s = "T_WRITE";
      T_READ  : cmd_s = "T_READ";
      default : cmd_s = "UNKNOWN";
    endcase

    return $sformatf(
      "[APB_BUS_TRANS] cmd=%s psel=%0b paddr=0x%04h pwrite=%0b penable=%0b pwdata=0x%04h pstrb=0x%0h | pready=%0b prdata=0x%04h",
      cmd_s, psel, paddr, pwrite, penable, pwdata, pstrb, pready, prdata
    );
  endfunction

  //--------------------------------------------------------------------------
  // UVM Field Registration
  //--------------------------------------------------------------------------
  `uvm_object_utils_begin(apb_bus_trans_c)
    `uvm_field_enum(cmd_t,     cmd,     UVM_ALL_ON)
    `uvm_field_int(psel,                UVM_ALL_ON)
    `uvm_field_int(paddr,               UVM_ALL_ON)
    `uvm_field_int(penable,             UVM_ALL_ON)
    `uvm_field_int(pwrite,              UVM_ALL_ON)
    `uvm_field_int(pwdata,              UVM_ALL_ON)
    `uvm_field_int(pstrb,               UVM_ALL_ON)
    `uvm_field_int(pready,              UVM_ALL_ON)
    `uvm_field_int(prdata,              UVM_ALL_ON)
  `uvm_object_utils_end

endclass : apb_bus_trans_c