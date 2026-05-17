/***************************************************************************
 * Design Name  : APB Interface
 * Function     : Bundle APB signals for RX_APB DUT and UVM testbench
 * File Name    : testbench/interfaces/apb_intf.sv
 * Author       : Michael Su, Sr. Consultant, Sicada, Taiwan
 * Version      : 1.0
 * Purpose      : Definition APB interface for HW2 verification environment.
 *                Encapsulates APB address, data, control, and handshake signals.
 * Description  :
 *  - Parameterized APB interface for Master/Slave communication in UVM.
 *  - Contains all required signals for APB transfers including address,
 *    write/read control, data bus, byte strobe, and handshake signals.
 *  - Uses `modport` to distinguish between DUT-side signals and TB-side signals.
 *  - Designed to be instantiated in the top-level testbench and published
 *    via UVM config DB for APB Agent (Driver/Monitor).
 ****************************************************************************/

interface apb_intf (
  input bit clk,   				// Global clock for APB interface timing
	input	bit	rst_n,				// Global Reset for APB interface timing control
	input	bit	init_done			// Initialization Done, controlled by testbench
);

  //--------------------------------------------------------------------------
  // Signal Declarations (APB Interface)
  //--------------------------------------------------------------------------

  // APB Address Input
  logic [15:0]	paddr;		// Address bus (driven by TB in DUT modport)

  // APB Control Signals
  logic        	psel;			// Select signal: 1=device is selected
  logic        	penable;	// Enable signal: move to Access Phase (driven by TB)
  logic        	pwrite;		// Write command: 1=write, 0=read (driven by TB)

  // APB Data Input (Write Data) and Byte Strobe
  logic [15:0] 	pwdata;		// Write data bus (driven by TB)
  logic [1:0] 	pstrb; 		// Byte strobe: which bytes of pwdata are valid (driven by TB)

  // APB Ready and Read Data (DUT-driven)
  wire  				pready; 	// Ready signal: indicates transfer completion or No Wait (driven by DUT)
  wire [15:0] 	prdata;		// Read data bus: data returned by DUT for read operations (driven by DUT)


  //----------------------------------------------------------------------  
  // Interface initialization Task
  //----------------------------------------------------------------------  
	task initialize();
		psel 		<= 'd0 ;
		paddr 	<= 'd0 ;
		penable <= 'd0 ;
		pwrite 	<= 'd0 ;
		pwdata 	<= 'd0 ;
		pstrb 	<= 'd0 ;
	endtask

	task	wait_reset ;
		wait (rst_n === 1'b0) ;
	endtask

	task	wait_init_done ;
		wait (init_done === 1'b1) ;
	endtask

  //--------------------------------------------------------------------------
  // Modport Declarations
  //--------------------------------------------------------------------------

  // modport for DUT instantiation: signals entering and leaving DUT
  // - Inputs to DUT (driven by TB): paddr, penable, pwrite, pwdata, pstrb
  // - Outputs from DUT (driven by DUT, sampled by TB): pready, prdata
  modport dut (
    input  psel,    	// Select Signal from TB to DUT
    input  paddr,    	// Address from TB to DUT
    input  penable,  	// Enable control from TB to DUT
    input  pwrite,   	// Write control from TB to DUT
    input  pwdata,   	// Write data from TB to DUT
    input  pstrb,    	// Byte strobe from TB to DUT
    output pready,   	// Ready signal from DUT to TB
    output prdata    	// Read data from DUT to TB
  );

  // modport for Testbench (TB) side: TB drives bus signals, TB monitors ready/data
  // - Inputs to TB (driven by DUT): pready, prdata
  // - Outputs from TB (driven by TB, sampled by DUT): paddr, penable, pwrite, pwdata, pstrb
  modport tb (
    input  pready,   	// Ready signal from DUT
    input  prdata,   	// Read data from DUT
    output psel,    	// Select Signal driven by TB
    output paddr,    	// Address bus driven by TB
    output penable,  	// Enable driven by TB
    output pwrite,   	// Write control driven by TB
    output pwdata,   	// Write data driven by TB
    output pstrb     	// Byte strobe driven by TB
  );

endinterface : apb_intf