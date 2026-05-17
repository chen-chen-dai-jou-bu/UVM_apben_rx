/******************************************************************************
 * File Name  : enable_cfg.sv
 * Class Name : enable_cfg_c
 * Function   : Shared config object for cross-component communication
 *****************************************************************************/

class enable_cfg_c extends uvm_object;
  `uvm_object_utils(enable_cfg_c)

  bit conv_en_flag;

  function new(string name = "enable_cfg_c");
    super.new(name);
    conv_en_flag = 1'b0;
  endfunction

  function void reset();
    conv_en_flag = 1'b0;
  endfunction

endclass : enable_cfg_c