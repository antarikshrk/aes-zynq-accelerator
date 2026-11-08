`timescale 1ns/1ps
module tb_top;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import aes_tb_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;

    aes_if vif (clk);

    logic [31:0] key_rounds [0:10][0:3];

    key_schedule u_key (
        .sys_clk      (clk),
        .sys_rst_n    (vif.rst_n),
        .key_load     (vif.key_load),
        .key_in       (vif.key_in),
        .key_rounds   (key_rounds),
        .is_computing (vif.is_computing),
        .key_ready    (vif.key_ready)
    );

    aes_core u_core (
        .sys_clk             (clk),
        .sys_rst_n           (vif.rst_n),
        .key_ready           (vif.key_ready),
        .key_rounds          (key_rounds),
        .sync_in_fifo_valid  (vif.in_valid),
        .sync_out_fifo_ready (vif.out_ready),
        .aes_data_in         (vif.data_in),
        .aes_data_out        (vif.data_out),
        .aes_done            (vif.done),
        .aes_invalid         (vif.invalid)
    );

    initial begin
        vif.rst_n = 0;
        repeat (5) @(posedge clk);
        vif.rst_n <= 1;
    end

    initial begin
        uvm_config_db#(virtual aes_if)::set(null, "*", "vif", vif);
        run_test("aes_kat_test");
    end

    initial begin
        #5ms;
        `uvm_fatal("TB_TOP", "timeout")
    end
endmodule
