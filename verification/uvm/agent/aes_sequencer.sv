/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_sequencer.sv
*
* Sequencer that passes the AES seq items from the sequences to the driver.
-------------------------------------------------------------------------------------------------*/

import uvm_pkg::*;
`include "uvm_macros.svh"

class aes_sequencer extends uvm_sequencer #(aes_seq_item);
  `uvm_component_utils(aes_sequencer)

  function new(string name = "aes_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
endclass : aes_sequencer
