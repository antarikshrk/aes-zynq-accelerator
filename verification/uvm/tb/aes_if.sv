/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_if.sv
*
* Interface between the UVM testbench and the key scheduler + AES core signals.
-------------------------------------------------------------------------------------------------*/

interface aes_if(input logic clk_i, input logic rst_ni);
timeunit 1ns;
timeprecision 100ps;

    localparam TB_WIDTH = 128;

    // Define actual DUT signals here
    // Key scheduler
    logic key_load_i;
    logic [TB_WIDTH-1:0] key_i;
    logic key_ready_o;

    // Plaintext in
    logic valid_i;
    logic ready_o;
    logic tlast_i;
    logic [TB_WIDTH-1:0] data_i;

    // Ciphertext out
    logic valid_o;
    logic ready_i;
    logic tlast_o;
    logic [TB_WIDTH-1:0] data_o;

endinterface : aes_if
