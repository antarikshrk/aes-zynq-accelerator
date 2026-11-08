`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_out)

class aes_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(aes_scoreboard)

    uvm_analysis_imp_in  #(aes_seq_item, aes_scoreboard) in_imp;
    uvm_analysis_imp_out #(aes_seq_item, aes_scoreboard) out_imp;

    aes_seq_item expected_q[$];
    int pass_count;
    int fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        in_imp  = new("in_imp", this);
        out_imp = new("out_imp", this);
    endfunction

    function void write_in(aes_seq_item t);
        bit [127:0] ct;
        aes_dpi_encrypt(t.key, t.plaintext, ct);
        t.ciphertext = ct;
        expected_q.push_back(t);
    endfunction

    function void write_out(aes_seq_item t);
        aes_seq_item exp;

        if (expected_q.size() == 0) begin
            `uvm_error("SB", $sformatf("got output %h with no matching input", t.ciphertext))
            fail_count++;
            return;
        end

        exp = expected_q.pop_front();
        if (t.ciphertext == exp.ciphertext) begin
            pass_count++;
            `uvm_info("SB", $sformatf("PASS %s", exp.convert2string()), UVM_HIGH)
        end else begin
            fail_count++;
            `uvm_error("SB", $sformatf("FAIL id=%0d key=%h pt=%h exp=%h got=%h",
                       exp.id, exp.key, exp.plaintext, exp.ciphertext, t.ciphertext))
        end
    endfunction

    function void check_phase(uvm_phase phase);
        if (expected_q.size() != 0)
            `uvm_error("SB", $sformatf("%0d blocks went in but never came out", expected_q.size()))
        if (pass_count == 0)
            `uvm_error("SB", "no blocks were checked")
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SB", $sformatf("passed=%0d failed=%0d missing=%0d",
                  pass_count, fail_count, expected_q.size()), UVM_NONE)
    endfunction
endclass
