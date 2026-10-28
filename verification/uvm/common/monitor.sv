/*ECE 8903: FPGA Design and Verification
monitor.sv: Monitor (Reusability), monitor the DUT Outputs
*/
class monitor extends uvm_monitor;
    `uvm_component_utils(monitor)

    virtual common_if vif;

    uvm_analysis_port #(seq_item) actual_ap;

    function new(string name = "monitor");
        super.new(name);
        actual_ap = new("actual_ap");
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual generic_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Virtual interface not configured")
    endfunction

    virtual task run_phase(uvm_phase phase);
        seq_item observed;
        forever begin
            observed = seq_item::type_id::create("observed");
            //Add DUT Specific Read and Publish to actual_ap
        end
    endtask

endclass