/*ECE 8903: FPGA Design and Verification
seq_item.sv: Seq Item (Reusability), transaction object which carries the input data, expected and observed
*/
class seq_item extends uvm_sequence_item;
    `uvm_object_utils(seq_item)
    rand bit [127:0] data_in;
    bit      [127:0] expected;
    bit      [127:0] observed;

    //Generate a Constructor
    function new(string name = "seq_item");
        super.new(name);
    endfunction 

endclass