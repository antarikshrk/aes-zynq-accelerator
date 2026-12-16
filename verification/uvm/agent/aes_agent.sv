/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_agent.sv
*
* Agent for the AES core. Creates the driver, monitor, and sequencer, hands them the vif, and hooks the sequencer up to the driver.
-------------------------------------------------------------------------------------------------*/

import uvm_pkg::*;
`include "uvm_macros.svh"

class aes_agent extends uvm_agent;
  `uvm_component_utils(aes_agent)

  aes_driver     drv;
  aes_monitor    mon;
  aes_sequencer  seqr;

  // DUT virtual interface
  virtual aes_if vif;

  function new(string name="aes_agent", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    void'(uvm_config_db#(uvm_active_passive_enum)::get(this, "", "is_active", is_active));

    // get vif once at the agent level (optional but clean)
    void'(uvm_config_db#(virtual aes_if)::get(this, "", "vif", vif));

    //create monitor
    mon = aes_monitor::type_id::create("mon", this);

    // Active creates driver & sequencer
    if (is_active == UVM_ACTIVE) begin
      drv  = aes_driver    ::type_id::create("drv",  this);
      seqr = aes_sequencer ::type_id::create("seqr", this);
    end

    if (vif != null) begin
      uvm_config_db#(virtual aes_if)::set(this, "mon", "vif", vif);
      if (is_active == UVM_ACTIVE) begin
        uvm_config_db#(virtual aes_if)::set(this, "drv", "vif", vif);
      end
    end
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (is_active == UVM_ACTIVE) begin
      drv.seq_item_port.connect(seqr.seq_item_export);
    end
  endfunction : connect_phase

endclass : aes_agent
