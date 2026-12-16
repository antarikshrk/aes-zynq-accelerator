/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_sb.sv
*
* Scoreboard that checks each ciphertext against the tiny-AES C model (through DPI-C) and keeps track of passes/fails.
-------------------------------------------------------------------------------------------------*/

import uvm_pkg::*;
`include "uvm_macros.svh"

// C golden model: verification/dpi/aes_dpi.c
import "DPI-C" function void aes_dpi_encrypt(input  bit [127:0] key,
                                             input  bit [127:0] pt,
                                             output bit [127:0] ct);

class aes_sb extends uvm_scoreboard;
  `uvm_component_utils(aes_sb)

  uvm_analysis_imp #(aes_seq_item, aes_sb) imp;

  int num_in, num_correct, num_incorrect;

  // Functional coverage: 0 = all zeros, 1 = all ones, 2 = anything else
  bit [1:0]   key_type, pt_type;
  bit         same_key;      // 1 if this block used the same key as the last one
  bit [3:0]   ct_nibble;     // top 4 bits of the ciphertext
  bit [127:0] last_key;
  bit         first_block = 1;

  covergroup aes_cg;
    cp_key_type : coverpoint key_type  { bins zeros = {0}; bins ones = {1}; bins random = {2}; }
    cp_pt_type  : coverpoint pt_type   { bins zeros = {0}; bins ones = {1}; bins random = {2}; }
    cp_same_key : coverpoint same_key  { bins new_key = {0}; bins same_key = {1}; }
    cp_ct_top   : coverpoint ct_nibble { bins value[] = {[0:15]}; }
  endgroup

  function new(string name = "aes_sb", uvm_component parent = null);
    super.new(name, parent);
    imp = new("imp", this);
    num_in = 0;
    num_correct = 0;
    num_incorrect = 0;
    aes_cg = new();
  endfunction

  function bit [1:0] classify(bit [127:0] value);
    if (value == '0)      return 0;
    else if (value == '1) return 1;
    else                  return 2;
  endfunction

  function automatic bit [127:0] compute_aes(bit [127:0] key, bit [127:0] plaintext);
    bit [127:0] ct;
    aes_dpi_encrypt(key, plaintext, ct);
    return ct;
  endfunction

  virtual function void write(aes_seq_item tr);
    bit [127:0] exp = compute_aes(tr.key, tr.plaintext);
    num_in++;

    if (tr.ciphertext === exp) begin
      num_correct++;
      `uvm_info(get_type_name(),
        $sformatf("OK: key=%h pt=%h ct=%h", tr.key, tr.plaintext, tr.ciphertext),
        UVM_LOW)
    end else begin
      num_incorrect++;
      `uvm_error(get_type_name(),
        $sformatf("MISMATCH: key=%h pt=%h exp=%h got=%h",
                  tr.key, tr.plaintext, exp, tr.ciphertext))
    end

    // Sample functional coverage
    key_type    = classify(tr.key);
    pt_type     = classify(tr.plaintext);
    same_key    = !first_block && (tr.key == last_key);
    ct_nibble   = tr.ciphertext[127:124];
    aes_cg.sample();
    last_key    = tr.key;
    first_block = 0;
  endfunction

  virtual function void report_phase(uvm_phase phase);
    `uvm_info(get_type_name(),
      $sformatf("Report:\n\n   Scoreboard: Simulation Statistics \n     Num In:   %0d     Num Correct: %0d\n     Num Incorrect: %0d\n",
                num_in, num_correct, num_incorrect),
      UVM_LOW)

    `uvm_info(get_type_name(),
      $sformatf("Functional Coverage: %0.2f%%", aes_cg.get_coverage()),
      UVM_NONE)

    if (num_incorrect > 0)
      `uvm_error(get_type_name(), "Status:\n\nSimulation FAILED\n")
    else
      `uvm_info(get_type_name(), "Status:\n\nSimulation PASSED\n", UVM_NONE)
  endfunction
endclass : aes_sb
