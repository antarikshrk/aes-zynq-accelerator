class aes_driver extends uvm_driver #(aes_seq_item);
    `uvm_component_utils(aes_driver)

    virtual aes_if vif;
    int            stall_pct = 0;
    bit [127:0]    cur_key;
    bit            key_loaded = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual aes_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "no virtual interface")
        void'(uvm_config_db#(int)::get(this, "", "stall_pct", stall_pct));
    endfunction

    task run_phase(uvm_phase phase);
        vif.key_load  <= 0;
        vif.key_in    <= 0;
        vif.in_valid  <= 0;
        vif.data_in   <= 0;
        vif.out_ready <= 1;

        @(posedge vif.clk iff vif.rst_n);
        fork
            drive_out_ready();
        join_none

        forever begin
            seq_item_port.get_next_item(req);

            if (!key_loaded || req.key != cur_key)
                load_key(req.key);

            vif.in_valid <= 1;
            vif.data_in  <= req.plaintext;
            @(posedge vif.clk);
            vif.in_valid <= 0;
            repeat (req.gap) @(posedge vif.clk);

            seq_item_port.item_done();
        end
    endtask

    task load_key(bit [127:0] key);
        vif.in_valid <= 0;
        @(posedge vif.clk);
        while (!vif.invalid) @(posedge vif.clk);

        vif.key_load <= 1;
        vif.key_in   <= key;
        @(posedge vif.clk);
        vif.key_load <= 0;
        @(posedge vif.clk iff vif.key_ready);

        cur_key    = key;
        key_loaded = 1;
    endtask

    task drive_out_ready();
        forever begin
            @(posedge vif.clk);
            vif.out_ready <= ($urandom_range(99) >= stall_pct);
        end
    endtask
endclass
