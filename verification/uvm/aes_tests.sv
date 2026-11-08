class aes_base_test extends uvm_test;
    `uvm_component_utils(aes_base_test)

    aes_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = aes_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    function void report_phase(uvm_phase phase);
        uvm_report_server rs = uvm_report_server::get_server();
        if (rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL) == 0)
            `uvm_info("TEST", "*** TEST PASSED ***", UVM_NONE)
        else
            `uvm_info("TEST", "*** TEST FAILED ***", UVM_NONE)
    endfunction
endclass


class aes_kat_test extends aes_base_test;
    `uvm_component_utils(aes_kat_test)

    string vec_file = "../vectors/fips197_kat.txt";

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        aes_file_seq seq = aes_file_seq::type_id::create("seq");
        seq.vec_file = vec_file;
        phase.raise_objection(this);
        seq.start(env.agent.sqr);
        #500ns;
        phase.drop_objection(this);
    endtask
endclass


class aes_edge_test extends aes_kat_test;
    `uvm_component_utils(aes_edge_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
        vec_file = "../vectors/edge_vectors.txt";
    endfunction
endclass


class aes_rand_test extends aes_base_test;
    `uvm_component_utils(aes_rand_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        aes_rand_seq seq = aes_rand_seq::type_id::create("seq");
        phase.raise_objection(this);
        seq.start(env.agent.sqr);
        #500ns;
        phase.drop_objection(this);
    endtask
endclass


class aes_stall_test extends aes_rand_test;
    `uvm_component_utils(aes_stall_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        uvm_config_db#(int)::set(this, "env.agent.drv", "stall_pct", 30);
        super.build_phase(phase);
    endfunction
endclass
