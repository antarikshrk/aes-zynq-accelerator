/*-----------------------------------------------------------------------------------------------
* File Name     :   aes_seq_lib.sv
*
* Sequence library for the AES core. Base cases first (FIPS-197 KAT, all zeros, all ones, same key), then a random sequence.
-------------------------------------------------------------------------------------------------*/

// Example sequence extending the base sequence
class simple_aes_seq extends base_aes_seq;

    // UVM Component Macro
    `uvm_object_utils(simple_aes_seq)

    // UVM Constructor
    function new(string name = "simple_aes_seq");
        super.new(name);
    endfunction : new

    // Sequence body definition
    virtual task body();
        `uvm_info(get_type_name(), "Executing simple sequence", UVM_LOW)
        `uvm_do(req)
    endtask : body

endclass : simple_aes_seq

//FIPS-197 Appendix C.1 known answer (expect 69c4e0d86a7b0430d8cdb78070b4c55a)
class kat_aes_seq extends base_aes_seq;
  `uvm_object_utils(kat_aes_seq)
  function new(string name="kat_aes_seq"); super.new(name); endfunction
  virtual task body();
    `uvm_create(req)
    req.key       = 128'h000102030405060708090a0b0c0d0e0f;
    req.plaintext = 128'h00112233445566778899aabbccddeeff;
    `uvm_send(req)
  endtask
endclass

//key == 0 and plaintext == 0
class zeros_aes_seq extends base_aes_seq;
  `uvm_object_utils(zeros_aes_seq)
  function new(string name="zeros_aes_seq"); super.new(name); endfunction
  virtual task body();
    `uvm_create(req)
    req.key       = '0;
    req.plaintext = '0;
    `uvm_send(req)
  endtask
endclass

//key == all ones and plaintext == all ones
class ones_aes_seq extends base_aes_seq;
  `uvm_object_utils(ones_aes_seq)
  function new(string name="ones_aes_seq"); super.new(name); endfunction
  virtual task body();
    `uvm_create(req)
    req.key       = '1;
    req.plaintext = '1;
    `uvm_send(req)
  endtask
endclass

//Same key, different plaintexts
class same_key_aes_seq extends base_aes_seq;
  `uvm_object_utils(same_key_aes_seq)
  function new(string name="same_key_aes_seq"); super.new(name); endfunction
  virtual task body();
    bit [127:0] k = {$urandom, $urandom, $urandom, $urandom};
    repeat (10) begin
      `uvm_create(req)
      void'(req.randomize() with { key == k; });
      `uvm_send(req)
    end
  endtask
endclass

//Random Tests: many back-to-back transactions
class random_aes_seq extends base_aes_seq;
  `uvm_object_utils(random_aes_seq)
  int unsigned n;
  function new(string name="random_aes_seq"); super.new(name); endfunction
  virtual task body();
    // xsim can't randomize() a sequence object, so pick n directly (tune to push coverage)
    n = $urandom_range(50, 150);
    repeat (n) begin
      `uvm_create(req)
      assert(req.randomize());
      `uvm_send(req)
    end
  endtask
endclass
