/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_monitor.sv
*
* Monitor for the AES core. Grabs the key, plaintext, and ciphertext whenever valid_o goes high and sends them to the scoreboard.
-------------------------------------------------------------------------------------------------*/

import uvm_pkg::*;
`include "uvm_macros.svh"

class aes_monitor extends uvm_component;
  `uvm_component_utils(aes_monitor)

  virtual aes_if vif;
  uvm_analysis_port #(aes_seq_item) ap;

  function new(string name = "aes_monitor", uvm_component parent = null);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual aes_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "aes_monitor: virtual interface not set (key='vif')")
  endfunction

  virtual task run_phase(uvm_phase phase);
    // Reset is active low: wait for it to assert, then deassert
    if (vif.rst_ni === 1'b1) @(negedge vif.rst_ni);
    @(posedge vif.rst_ni);
    @(posedge vif.clk_i);

    forever begin
      @(posedge vif.clk_i);
      if (vif.valid_o) begin
        aes_seq_item tr = aes_seq_item::type_id::create("mon_tr", this);
        tr.key        = vif.key_i;
        tr.plaintext  = vif.data_i;
        tr.ciphertext = vif.data_o;
        ap.write(tr);
      end
    end
  endtask
endclass : aes_monitor
