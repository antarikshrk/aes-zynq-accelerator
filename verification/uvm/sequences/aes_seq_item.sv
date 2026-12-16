/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_seq_item.sv
*
* Sequence item for one AES block: random key and plaintext, plus the ciphertext that comes out of the DUT.
-------------------------------------------------------------------------------------------------*/

class aes_seq_item extends uvm_sequence_item;

    localparam TB_WIDTH = 128;

    // Data fields for the transaction
    rand bit [TB_WIDTH-1:0] key, plaintext;

    bit [TB_WIDTH-1:0] ciphertext;

    // UVM Component Macro
    `uvm_object_utils_begin(aes_seq_item)
        // Register data fields for randomization and recording
        `uvm_field_int(key, UVM_ALL_ON)
        `uvm_field_int(plaintext, UVM_ALL_ON)
        `uvm_field_int(ciphertext, UVM_ALL_ON)
    `uvm_object_utils_end

    // UVM Constructor
    function new(string name = "aes_seq_item");
        super.new(name);
    endfunction : new

    // No constraints needed: every 128-bit key and plaintext is a valid AES input

endclass : aes_seq_item
