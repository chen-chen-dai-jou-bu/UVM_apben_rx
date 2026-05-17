`timescale 1ns/100ps
/****************************************************************
* Design            : Serial In and Parallel Out, From 8 bits to 32 bits
* Original Author   : Michael Su, Sr. Consultant, SiCADA
* Version           : 1.7
* Modification Date : 2025-05-28
* Modified by       : Hua-Chen Wu
* Modifications     :
*   ??flush_partial:
*       ??per updated spec, when RXDV deasserts with leftover bytes
*         (byte_no != 2?™b00), do NOT output immediately;
*         instead enter a pad-zero phase of (4 - byte_no) cycles,
*         then assert valid_out once after full 4-byte beat.
*       ??add flush_cnt to count pad cycles, ensuring fixed 4-cycle interval
*         between valid_out pulses regardless of leftover bytes.
*   ??pack_lsbfirst:
*       ??change data packing into LSB-first order instead of MSB-first
*       ??implement packing by OR'ing new byte into proper 8-bit slot:
*           data_out <= data_out | (rxd << (8 * byte_no));
*       ??update byte_vld mask shifting to LSB-first for both full and partial words
*   ??pack_lsbfirst_eco:
*       ??beat-boundary clear: on first byte of each 4-byte beat,
*         clear data_out before OR-accumulating new byte to avoid residual bits
*   ??fix_byte_no_increment:
*       ??ensure byte_no is incremented when receiving the first byte
*         so that subsequent bytes advance correctly and valid_out can fire
****************************************************************/
module sipo8to32 (
    input             clk,         // Clock input
    input             rst_n,       // Asynchronous reset (active low), synchronous release
    input             conv_en,     // Conversion enable: hold high during valid bytes
    input             rxdv,        // RX data valid indicator
    input       [7:0] rxd,         // Incoming serial byte
    output reg        valid_out,   // Asserted when a 32-bit word is ready
    output reg  [3:0] byte_vld,    // One-hot mask of valid bytes in data_out
    output reg [31:0] data_out     // Assembled 32-bit parallel output
);
`protect128
  // byte_no    : position within 4-byte window (00,01,10,11)
  // byte_cnt   : total count of bytes received (for debug/extensions)
  // rxing      : high when in receive or flush state
  // flush_cnt  : counts pad-zero cycles during partial-flush
  reg [1:0] byte_no;
  reg [5:0] byte_cnt;
  reg       rxing;
  reg [1:0] flush_cnt;

  // Sequential logic: pack bytes, handle full & partial flush, generate valid_out/byte_vld
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      // Asynchronous reset: clear all pipeline and state
      byte_no    <= 2'b00;
      byte_vld   <= 4'b0000;
      data_out   <= 32'h0000_0000;
      valid_out  <= 1'b0;
      byte_cnt   <= 6'd0;
      rxing      <= 1'b0;
      flush_cnt  <= 2'd0;
    end
    // --- Normal receive: one byte per cycle when conv_en & rxdv are high ---
    else if (conv_en && rxdv) begin
      byte_cnt  <= byte_cnt + 1;          // Increment byte counter
      rxing     <= 1'b1;                  // Mark active reception
      flush_cnt <= 2'd0;                  // reset pad-zero counter

      // LSB-first packing with beat-boundary clear:
      //  - On first byte of each beat (byte_no==00), clear old beat data
      //  - On subsequent bytes, OR-accumulate into correct 8-bit slot
      case (byte_no)
        2'b00: data_out <= (rxd << 0);     // clear + insert bits[7:0]
        default: data_out <= data_out | (rxd << (8 * byte_no));
      endcase

      // Update byte_vld mask and valid_out based on byte_no (LSB-first)
      case (byte_no)
        2'b00: begin
          byte_no    <= byte_no + 1;       // Advance position on first byte
          byte_vld   <= 4'b0001;           // first byte ??LSB mask
          valid_out  <= 1'b0;              // not yet a full word
        end
        2'b11: begin
          byte_vld   <= 4'b1111;           // all 4 bytes valid
          valid_out  <= 1'b1;              // full word ready
          byte_no    <= 2'b00;             // wrap position for next beat
        end
        default: begin
          byte_vld   <= (byte_vld << 1) | 4'b0001; // shift mask left, add LSB
          valid_out  <= 1'b0;              // still building
          byte_no    <= byte_no + 1;       // advance position
        end
      endcase
    end
    // --- Partial-flush: pad zeros until full 4-byte beat before output ---
    else if (!rxdv && rxing && byte_no != 2'b00) begin
      if (flush_cnt < (4 - byte_no - 1)) begin
        // Still padding zeros: simply count cycles
        flush_cnt <= flush_cnt + 1;
        valid_out <= 1'b0;
      end
      else begin
        // Final pad cycle reached ??output partial word
        valid_out <= 1'b1;               // word ready after fixed interval
        rxing     <= 1'b0;               // exit receive/flush state
        byte_no   <= 2'b00;              // reset position
        flush_cnt <= 2'd0;               // clear pad counter
        // data_out & byte_vld remain unchanged to show leftover bytes
      end
    end
    // --- Idle: clear outputs between packets ---
    else begin
      byte_vld   <= 4'b0000;
      valid_out  <= 1'b0;
      data_out   <= 32'h0000_0000;
      byte_no    <= 2'b00;
      rxing      <= 1'b0;
      flush_cnt  <= 2'd0;
    end
  end
`endprotect128

endmodule