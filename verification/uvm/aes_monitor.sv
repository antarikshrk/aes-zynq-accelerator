class aes_monitor extends uvm_monitor;
    `uvm_component_utils(aes_monitor)

    virtual aes_if vif;
    uvm_analysis_port #(aes_seq_item) in_ap;
    uvm_analysis_port #(aes_seq_item) out_ap;

    bit [127:0] cur_key;
    bit [127:0] last_key;
    bit         have_key;
    bit         prev_valid;
    int         in_count;
    int         out_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        in_ap  = new("in_ap", this);
        out_ap = new("out_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual aes_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "no virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        aes_seq_item item;

        forever begin
            @(posedge vif.clk);

            if (!vif.rst_n) begin
                prev_valid = 0;
                continue;
            end

            if (vif.key_load)
                cur_key = vif.key_in;

            if (vif.in_valid) begin
                item = aes_seq_item::type_id::create("in_item");
                item.key          = cur_key;
                item.plaintext    = vif.data_in;
                item.id           = in_count++;
                item.back_to_back = prev_valid;
                item.new_key      = !have_key || cur_key != last_key;
                last_key = cur_key;
                have_key = 1;
                in_ap.write(item);
            end
            prev_valid = vif.in_valid;

            if (vif.done) begin
                item = aes_seq_item::type_id::create("out_item");
                item.ciphertext = vif.data_out;
                item.id         = out_count++;
                out_ap.write(item);
            end
        end
    endtask
endclass
