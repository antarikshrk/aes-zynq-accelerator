/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_tb_top.sv
*
* Top level testbench. Makes the clock and reset, hooks up the key scheduler and AES core to the interface, and starts the UVM test.
-------------------------------------------------------------------------------------------------*/

module aes_tb_top;

    timeunit 1ns;
    timeprecision 100ps;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import aes_test_pkg::*;
    import aes_seq_pkg::*;
    import aes_agent_pkg::*;
    import aes_env_pkg::*;

    logic clk = 0;
    logic rst_n = 1;

    always #5ns clk = ~clk;   // 100 MHz

    // Reset is active low
    initial begin
        rst_n = 0;
        #50ns rst_n = 1;
    end

    // Interface instantiation
    aes_if if0(clk, rst_n);

    // DUT instantiation: key scheduler + AES core
    logic [31:0] key_rounds [0:10][0:3];
    logic        key_pulse;      // key_schedule only pulses key_ready for one cycle
    logic        is_computing;

    key_schedule key_dut(
        .sys_clk(clk),
        .sys_rst_n(rst_n),
        .key_load(if0.key_load_i),
        .key_in(if0.key_i),
        .key_rounds(key_rounds),
        .is_computing(is_computing),
        .key_ready(key_pulse));

    // aes_core needs key_ready held high (docs/rtl_issues.md #1): hold it until the next key load
    always_ff @(posedge clk) begin
        if (!rst_n || if0.key_load_i) if0.key_ready_o <= 1'b0;
        else if (key_pulse)           if0.key_ready_o <= 1'b1;
    end

    aes_core dut(
        .sys_clk(clk),
        .sys_rst_n(rst_n),
        .key_ready(if0.key_ready_o),
        .key_rounds(key_rounds),
        .sync_in_fifo_tlast(if0.tlast_i),
        .sync_in_fifo_valid(if0.valid_i),
        .sync_in_fifo_ready(if0.ready_o),
        .aes_data_in(if0.data_i),
        .aes_data_out(if0.data_o),
        .sync_out_fifo_tlast(if0.tlast_o),
        .sync_out_fifo_valid(if0.valid_o),
        .sync_out_fifo_ready(if0.ready_i));

    initial begin
        // Waveforms: $shm_open/$shm_probe are Xcelium-only. In xsim, waves are
        // saved with the -wdb option in run.bat (open the .wdb in Vivado).
        // Store the virtual interface handle 'if0' in the UVM configuration database
        // under the field name "vif" so all components under uvm_root can access it.
        uvm_config_db #(virtual aes_if)::set(uvm_root::get(), "*", "vif", if0);
        run_test();
    end

endmodule : aes_tb_top
