class aes_coverage extends uvm_subscriber #(aes_seq_item);
    `uvm_component_utils(aes_coverage)

    int key_type;
    int pt_type;
    bit back_to_back;
    bit new_key;

    covergroup aes_cg;
        cp_key: coverpoint key_type {
            bins zero    = {0};
            bins ones    = {1};
            bins one_hot = {2};
            bins random  = {3};
        }
        cp_pt: coverpoint pt_type {
            bins zero    = {0};
            bins ones    = {1};
            bins one_hot = {2};
            bins random  = {3};
        }
        cp_b2b:     coverpoint back_to_back;
        cp_new_key: coverpoint new_key;
        x_key_pt:   cross cp_key, cp_pt;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        aes_cg = new();
    endfunction

    function int classify(bit [127:0] v);
        if (v == 0)       return 0;
        if (&v)           return 1;
        if ($onehot(v))   return 2;
        return 3;
    endfunction

    function void write(aes_seq_item t);
        key_type     = classify(t.key);
        pt_type      = classify(t.plaintext);
        back_to_back = t.back_to_back;
        new_key      = t.new_key;
        aes_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf("functional coverage = %0.1f%%", aes_cg.get_coverage()), UVM_NONE)
    endfunction
endclass
