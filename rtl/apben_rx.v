`timescale 1ns/100ps
/********************************************************************************
*
* Design	: Software Enabled 8 to 32 bit Converter
* Function	: Write Register and then transform 8 bits input to 32 bits output
* rx_eng	: 8 bits to 32 bits converter
* reg_apb : APB Interface Registter
*
* Author: 	Michael Su, Sr. Consultant, Sicada, Taiwan
*
*********************************************************************************/

module apben_rx (
	input   				clk,       	// clock input, one tick stands for 1 second
	input         	rst_n,     	// Asynchronous reset, active low
	// Converter Input
  input         	rxdv,  			// Active high to indicate that rxd is vali
	input	[7:0]			rxd,				// Input data
	// APB Register Input
	input						psel,				// APB PSEL Input to indicate device is selected
	input	[15:0]		paddr,			// APB Address Input
	input	[15:0]		pwdata,			// APB Write Data
	input						pwrite,			// APB Write Command
	input						penable,		// APB Enable Signal
	input	[1:0]			pstrb,			// APB Strobe Signal
	// Converter Output
  output  				valid_out, 	// Active high to indicate output data is valid 
  output  				last, 			// Active high to indicate Last output data is valid 
	output	[9:0]		byte_cnt,		// Byte Valid 
  output	[31:0]	data_out, 	// 8 bit data output
	// APB Register Output
  output  				pready, 		// APB Ready 
  output	[15:0]	prdata 			// APB Read Data
) ;

// Reset Signal Qualifer
reg         rst_qual_n ;    // Final edge sync again to prevent glitch
reg	[1:0]		rst_sync_rn ;

always  @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        rst_qual_n <= 1'b0 ;
        rst_sync_rn <= 2'b0 ;
    end 
    else begin
        rst_qual_n <= &rst_sync_rn ;
        rst_sync_rn <= {rst_sync_rn[0], rst_n} ;
    end

end

// ----------------------------------------------------------------------
// Instantiate Register
// ----------------------------------------------------------------------
wire			conv_en ;		// Converter Enable
reg_apb	U_reg_apb (
	.clk (clk),
	.rst_n (rst_qual_n),
	.psel (psel),
	.paddr (paddr),
	.pwdata (pwdata),
	.pwrite (pwrite),
	.penable (penable),
	.pstrb (pstrb),
	.preadyout (pready),
	.rdata_reg (prdata),
	.conv_en (conv_en)
) ;


// ----------------------------------------------------------------------
// Instantiate 8 bits to 32 bits converter
// ----------------------------------------------------------------------
rx_eng	U_rx_eng (
	.clk(clk), 
  .rst_n(rst_qual_n), 
  .conv_en(conv_en),
	.rxdv(rxdv),
  .rxd(rxd),
	.valid_out(valid_out),
	.last(last),
	.byte_cnt (byte_cnt),
  .data_out(data_out)
) ;

endmodule