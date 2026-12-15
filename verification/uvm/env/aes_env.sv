/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_env.sv
*
* Environment for the AES testbench. Builds the agent and scoreboard and connects the monitor to the scoreboard.
-------------------------------------------------------------------------------------------------*/

class aes_env extends uvm_env;
  `uvm_component_utils(aes_env)

  aes_agent      agent;
  aes_sb sb;

  function new(string name = "aes_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent = aes_agent     ::type_id::create("agent", this);
    sb    = aes_sb::type_id::create("sb",    this);
  endfunction : build_phase

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.mon.ap.connect(sb.imp);
  endfunction : connect_phase

endclass : aes_env
