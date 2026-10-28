/*ECE 8903: FPGA Design and Verification
scoreboard.sv: Scoreboard (Reusability), compare the DUT Outputs with the Golden Model
*/

//Allow for both DPI-C and RTL Inputs
`uvm_analysis_imp_decl(_actual)
`uvm_analysis_imp_decl(_expected)

class scoreboard extends uvm_scoreboard;
  `uvm_component_utils(scoreboard)

  //Instantiate implementation ports
  uvm_analysis_imp_actual #(seq_item, scoreboard) actual_imp;
  uvm_analysis_imp_expected #(seq_item, scoreboard) expected_imp;
  
  seq_item actual_q[$];
  seq_item expected_q[$];

  int pass_count = 0;
  int fail_count = 0;

  function new(string name="scoreboard");
    super.new(name);
    actual_imp   = new("actual_imp", this);
    expected_imp = new("expected_imp", this);
  endfunction

  function void write_actual(seq_item item);
    `uvm_info("SB_Actual", $format("Received RTL Actual: Data=0x%0h", item.data))
    actual_q.push_back(item); //Load the Queue
    compare();
  endfunction

  function void write_expected(seq_item item);
    `uvm_info("SB_Expected", $format("Received DPI-C Expected: Data=0x%0h", item.data))
    expected_q.push_back(item); //Load the Queue
    compare();
  endfunction

  virtual function void compare();
    seq_item act;
    seq_item exp;
    while ((expected_q.size() > 0) && (actual_q.size() > 0)) begin
        exp = expected_q.pop_front();
        act = actual_q.pop_front();
        if (exp == act) begin
            pass_count++;
            `uvm_info("Scoreboard: Match", $sformatf("PASS! Match found for ID=%0d Data=0x%0h", act.id, act.data))
        end else begin
            fail_count++;
            `uvm_error("SB_MISMATCH", $sformatf("FAIL! Mismatch for ID=%0d. Exp=0x%0h, Act=0x%0h", act.id, exp.data, act.data))
        end
    end
  endfunction

  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);

    if (expected_q.size() != actual_q.size()) begin
        `uvm_error("Scoreboard: Transaction Count Mistmatch")
    end

    if (actual_q.size() != 0) begin
        `uvm_error("Scoreboard:",$sformatf("%0d actual transactions unmatched", actual_q.size()))
    end

    if (expected_q.size() != 0) begin
        `uvm_error("Scoreboard:",$sformatf("%0d expected transactions unmatched", expected_q.size()))
    end

    if (fail_count != 0) begin
        `uvm_error("Scoreboard: Verification Failure")
    end else if (pass_count == 0) begin
        `uvm_error("Scoreboard: No Transactions Compared")
    end else begin
        `uvm_info("Scoreboard", $sformatf("Test Passed: %0d #Comparisons", pass_count))
    end
  endfunction

  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("Scoreboard:", $sformatf("Final Score: Matches=%0d, Mismatches=%0d", pass_count, fail_count))
  endfunction

  
endclass //className extends superClass