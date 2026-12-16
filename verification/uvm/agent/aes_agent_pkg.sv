package aes_agent_pkg;
    `include "uvm_macros.svh"
    import uvm_pkg::*;
    import aes_seq_pkg::*;
    `include "aes_driver.sv"
    `include "aes_monitor.sv"
    `include "aes_sequencer.sv"
    `include "aes_agent.sv"
endpackage : aes_agent_pkg
