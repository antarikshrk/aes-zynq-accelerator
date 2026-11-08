typedef uvm_sequencer #(aes_seq_item) aes_sequencer;

class aes_agent extends uvm_agent;
    `uvm_component_utils(aes_agent)

    aes_sequencer sqr;
    aes_driver    drv;
    aes_monitor   mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = aes_monitor::type_id::create("mon", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sqr = aes_sequencer::type_id::create("sqr", this);
            drv = aes_driver::type_id::create("drv", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        if (get_is_active() == UVM_ACTIVE)
            drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
endclass
