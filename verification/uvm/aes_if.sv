interface aes_if (input logic clk);
    logic         rst_n;

    logic         key_load;
    logic [127:0] key_in;
    logic         key_ready;
    logic         is_computing;

    logic         in_valid;
    logic [127:0] data_in;
    logic         out_ready;
    logic [127:0] data_out;
    logic         done;
    logic         invalid;
endinterface
