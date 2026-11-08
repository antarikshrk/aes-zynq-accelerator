class aes_seq_item extends uvm_sequence_item;
    `uvm_object_utils(aes_seq_item)

    rand bit [127:0]    key;
    rand bit [127:0]    plaintext;
    rand int unsigned   gap;

    bit [127:0] ciphertext;
    bit         back_to_back;
    bit         new_key;
    int         id;

    constraint c_gap { gap dist {0 := 7, [1:3] := 3}; }

    function new(string name = "aes_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("id=%0d key=%h pt=%h ct=%h", id, key, plaintext, ciphertext);
    endfunction
endclass
