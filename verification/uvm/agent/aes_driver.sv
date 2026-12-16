/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_driver.sv
*
* Driver for the AES core. Loads the key, sends the plaintext in, then waits for the ciphertext before grabbing the next item.
-------------------------------------------------------------------------------------------------*/

import uvm_pkg::*;
`include "uvm_macros.svh"

class aes_driver extends uvm_driver #(aes_seq_item);
  `uvm_component_utils(aes_driver)

  virtual aes_if vif;

  function new(string name = "aes_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual aes_if)::get(this, "", "vif", vif))
      `uvm_fatal(get_type_name(), "aes_if virtual interface not set (key='vif')")
  endfunction

  virtual task reset_dut();
    vif.key_load_i  <= 1'b0;
    vif.key_i       <= '0;
    vif.valid_i     <= 1'b0;
    vif.tlast_i     <= 1'b0;
    vif.data_i      <= '0;
    vif.ready_i     <= 1'b1;   // Always ready to take the ciphertext

    // Reset is active low: wait for it to assert, then deassert
    if (vif.rst_ni === 1'b1) @(negedge vif.rst_ni);
    @(posedge vif.rst_ni);
    @(posedge vif.clk_i);
  endtask

  virtual task drive_txn(aes_seq_item tr);
    // Load the key and wait for the key scheduler to finish
    @(posedge vif.clk_i);
    vif.key_i      <= tr.key;
    vif.key_load_i <= 1'b1;

    @(posedge vif.clk_i);
    vif.key_load_i <= 1'b0;

    do @(posedge vif.clk_i); while (!vif.key_ready_o);

    // Send the plaintext for one cycle
    vif.data_i  <= tr.plaintext;
    vif.valid_i <= 1'b1;
    vif.tlast_i <= 1'b1;

    @(posedge vif.clk_i);
    vif.valid_i <= 1'b0;
    vif.tlast_i <= 1'b0;

    // wait for DUT to raise valid_o
    do @(posedge vif.clk_i); while (!vif.valid_o);
  endtask

  virtual task run_phase(uvm_phase phase);
    aes_seq_item tr;

    reset_dut();

    forever begin
      seq_item_port.get_next_item(tr);

      `uvm_info(get_type_name(),
        $sformatf("DRV: key=0x%0h, plaintext=0x%0h", tr.key, tr.plaintext),
        UVM_MEDIUM)

      drive_txn(tr);
      seq_item_port.item_done();
    end
  endtask
endclass : aes_driver
