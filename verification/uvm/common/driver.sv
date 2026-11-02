/*ECE 8903: FPGA Design and Verification
driver.sv: Driver (Reusability), toggle the DUT pins
*/
class driver extends uvm_driver #(seq_item);
    `uvm_component_utils(driver)
    virtual common_if vif; //Replace this with AES Core, Key Scheduler, or Key GPIO DUT
    uvm_analysis_port #(seq_item) expected_ap;
    
    //Create the Constructor
    function new(string name="driver");
        super.new(name);
        expected_ap = new("expected_ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual common_if)::get(this, "", "vif", vif))
            `uvm_fatal("Driver: Vritual Interface not Configured")
    endfunction

    virtual task run_phase(uvm_phase phase);
        seq_item req;
        seq_item expected;
        forever begin
            seq_item_port.get_next_item(req);
            //Add custom drivers for DUT
            seq_item_port.item_done();
        end

    endtask
endclass 