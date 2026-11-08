package aes_tb_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import "DPI-C" function void aes_dpi_encrypt(input bit [127:0] key,
                                                 input bit [127:0] pt,
                                                 output bit [127:0] ct);

    `include "aes_seq_item.sv"
    `include "aes_sequences.sv"
    `include "aes_driver.sv"
    `include "aes_monitor.sv"
    `include "aes_agent.sv"
    `include "aes_scoreboard.sv"
    `include "aes_coverage.sv"
    `include "aes_env.sv"
    `include "aes_tests.sv"
endpackage
