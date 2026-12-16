/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_test_lib.sv
*
* Test library for the AES core. One test per sequence, plus all_aes_test which runs every sequence in order.
-------------------------------------------------------------------------------------------------*/

// Example test that runs the simple example sequence
class simple_aes_test extends base_aes_test;

    // UVM Component Macro
    `uvm_component_utils(simple_aes_test)

    // UVM Constructor
    function new(string name = "simple_aes_test", uvm_component parent=null);
        super.new(name,parent);
    endfunction : new

    // Build phase
    virtual function void build_phase(uvm_phase phase);
    uvm_config_wrapper::set(this,
                            "env.agent.seqr.run_phase",   // was: sequencer
                            "default_sequence",
                            simple_aes_seq::get_type());
    super.build_phase(phase);
    endfunction : build_phase


endclass : simple_aes_test

// Run one sequence per test
class kat_aes_test extends base_aes_test;
  `uvm_component_utils(kat_aes_test)
  function new(string name="kat_aes_test", uvm_component parent=null); super.new(name,parent); endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_wrapper::set(this, "env.agent.seqr.run_phase", "default_sequence", kat_aes_seq::get_type());
    super.build_phase(phase);
  endfunction
endclass

class zeros_aes_test extends base_aes_test;
  `uvm_component_utils(zeros_aes_test)
  function new(string name="zeros_aes_test", uvm_component parent=null); super.new(name,parent); endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_wrapper::set(this, "env.agent.seqr.run_phase", "default_sequence", zeros_aes_seq::get_type());
    super.build_phase(phase);
  endfunction
endclass

class ones_aes_test extends base_aes_test;
  `uvm_component_utils(ones_aes_test)
  function new(string name="ones_aes_test", uvm_component parent=null); super.new(name,parent); endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_wrapper::set(this, "env.agent.seqr.run_phase", "default_sequence", ones_aes_seq::get_type());
    super.build_phase(phase);
  endfunction
endclass

class same_key_aes_test extends base_aes_test;
  `uvm_component_utils(same_key_aes_test)
  function new(string name="same_key_aes_test", uvm_component parent=null); super.new(name,parent); endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_wrapper::set(this, "env.agent.seqr.run_phase", "default_sequence", same_key_aes_seq::get_type());
    super.build_phase(phase);
  endfunction
endclass

class random_aes_test extends base_aes_test;
  `uvm_component_utils(random_aes_test)
  function new(string name="random_aes_test", uvm_component parent=null); super.new(name,parent); endfunction
  virtual function void build_phase(uvm_phase phase);
    uvm_config_wrapper::set(this, "env.agent.seqr.run_phase", "default_sequence", random_aes_seq::get_type());
    super.build_phase(phase);
  endfunction
endclass

class all_aes_test extends base_aes_test;
  `uvm_component_utils(all_aes_test)

  function new(string name="all_aes_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_top.finish_on_completion = 1;        // end when objections go to zero
  endfunction

  virtual function void start_of_simulation_phase(uvm_phase phase);
    uvm_root::get().set_timeout(2ms, 1);     // hard stop if something wedges
  endfunction

  virtual task run_phase(uvm_phase phase);
    base_aes_seq seqs[$];

    phase.raise_objection(this);
    seqs.push_back(kat_aes_seq     ::type_id::create("kat"));
    seqs.push_back(zeros_aes_seq   ::type_id::create("z"));
    seqs.push_back(ones_aes_seq    ::type_id::create("o"));
    seqs.push_back(same_key_aes_seq::type_id::create("sk"));
    seqs.push_back(random_aes_seq  ::type_id::create("rnd"));

    foreach (seqs[i]) begin
      if (seqs[i] == null)
        `uvm_fatal(get_type_name(), $sformatf("Failed to create sequence %0d", i))
      seqs[i].start(env.agent.seqr);
    end

    phase.drop_objection(this);
  endtask
endclass
