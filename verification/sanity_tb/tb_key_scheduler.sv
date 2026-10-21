/*ECE 8903: FPGA Design and Verification
Key Scheduler: Sanity Check Testbench - Verifies Basic Correctness, Reset Testing
Using Verilator 5.052 to Compile*/
`timescale 1ns/1ps
module tb_key_scheduler;
    logic sys_clk;
    logic sys_rst_n;
    logic key_load;           
    logic [127:0] key_in;
    logic [31:0] key_rounds [0:10][0:3]; 
    logic is_computing;              
    logic key_ready;

    key_schedule dut_key_schedule (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .key_load(key_load),           
        .key_in(key_in),
        .key_rounds(key_rounds),
        .is_computing(is_computing),              
        .key_ready(key_ready) 
    );

    initial sys_clk = 0;
    always #5 sys_clk = ~sys_clk;

    initial begin
        sys_clk = 0;
        key_load = 0;
        key_in = 127'b0;

        /*Assert the Reset*/
        #5;
        sys_rst_n = 1;
        #5;

        /*Test 1: Key Load Invalid -> State should be KEY_WAIT*/
        key_load = 0;
        key_in = 128'h0;

        assert (dut_key_schedule.current_state === dut_key_schedule.KEY_WAIT)
        else $error("FAIL: Current State is not KEY_WAIT, got %h",
                    dut_key_schedule.current_state);

        @(posedge sys_clk);
        #1;
        key_load = 1;
        key_in = 128'h000102030405060708090A0B0C0D0E0F;

        repeat (11) @(posedge sys_clk);
        #1;

        assert (dut_key_schedule.current_state === dut_key_schedule.KEY_LOAD)
        else $error("FAIL: KEY_LOAD not asserted");

        // Assert Round Key 0
        assert (
            dut_key_schedule.key_rounds[0][0] === 32'h00010203 &&
            dut_key_schedule.key_rounds[0][1] === 32'h04050607 &&
            dut_key_schedule.key_rounds[0][2] === 32'h08090A0B &&
            dut_key_schedule.key_rounds[0][3] === 32'h0C0D0E0F
        )
        else $error("FAIL Round Key 0");

        // Assert Round Key 1
        assert (
            dut_key_schedule.key_rounds[1][0] === 32'hD6AA74FD &&
            dut_key_schedule.key_rounds[1][1] === 32'hD2AF72FA &&
            dut_key_schedule.key_rounds[1][2] === 32'hDAA678F1 &&
            dut_key_schedule.key_rounds[1][3] === 32'hD6AB76FE
        )
        else $error("FAIL Round Key 1");

        // Assert Round Key 2
        assert (
            dut_key_schedule.key_rounds[2][0] === 32'hB692CF0B &&
            dut_key_schedule.key_rounds[2][1] === 32'h643DBDF1 &&
            dut_key_schedule.key_rounds[2][2] === 32'hBE9BC500 &&
            dut_key_schedule.key_rounds[2][3] === 32'h6830B3FE
        )
        else $error("FAIL Round Key 2");

        // Assert Round Key 3
        assert (
            dut_key_schedule.key_rounds[3][0] === 32'hB6FF744E &&
            dut_key_schedule.key_rounds[3][1] === 32'hD2C2C9BF &&
            dut_key_schedule.key_rounds[3][2] === 32'h6C590CBF &&
            dut_key_schedule.key_rounds[3][3] === 32'h0469BF41
        )
        else $error("FAIL Round Key 3");

        // Assert Round Key 4
        assert (
            dut_key_schedule.key_rounds[4][0] === 32'h47F7F7BC &&
            dut_key_schedule.key_rounds[4][1] === 32'h95353E03 &&
            dut_key_schedule.key_rounds[4][2] === 32'hF96C32BC &&
            dut_key_schedule.key_rounds[4][3] === 32'hFD058DFD
        )
        else $error("FAIL Round Key 4");

        // Assert Round Key 5
        assert (
            dut_key_schedule.key_rounds[5][0] === 32'h3CAAA3E8 &&
            dut_key_schedule.key_rounds[5][1] === 32'hA99F9DEB &&
            dut_key_schedule.key_rounds[5][2] === 32'h50F3AF57 &&
            dut_key_schedule.key_rounds[5][3] === 32'hADF622AA
        )
        else $error("FAIL Round Key 5");

        // Assert Round Key 6
        assert (
            dut_key_schedule.key_rounds[6][0] === 32'h5E390F7D &&
            dut_key_schedule.key_rounds[6][1] === 32'hF7A69296 &&
            dut_key_schedule.key_rounds[6][2] === 32'hA7553DC1 &&
            dut_key_schedule.key_rounds[6][3] === 32'h0AA31F6B
        )
        else $error("FAIL Round Key 6");

        // Assert Round Key 7
        assert (
            dut_key_schedule.key_rounds[7][0] === 32'h14F9701A &&
            dut_key_schedule.key_rounds[7][1] === 32'hE35FE28C &&
            dut_key_schedule.key_rounds[7][2] === 32'h440ADF4D &&
            dut_key_schedule.key_rounds[7][3] === 32'h4EA9C026
        )
        else $error("FAIL Round Key 7");

        // Assert Round Key 8
        assert (
            dut_key_schedule.key_rounds[8][0] === 32'h47438735 &&
            dut_key_schedule.key_rounds[8][1] === 32'hA41C65B9 &&
            dut_key_schedule.key_rounds[8][2] === 32'hE016BAF4 &&
            dut_key_schedule.key_rounds[8][3] === 32'hAEBF7AD2
        )
        else $error("FAIL Round Key 8");

        // Assert Round Key 9
        assert (
            dut_key_schedule.key_rounds[9][0] === 32'h549932D1 &&
            dut_key_schedule.key_rounds[9][1] === 32'hF0855768 &&
            dut_key_schedule.key_rounds[9][2] === 32'h1093ED9C &&
            dut_key_schedule.key_rounds[9][3] === 32'hBE2C974E
        )
        else $error("FAIL Round Key 9");

        // Assert Round Key 10
        assert (
            dut_key_schedule.key_rounds[10][0] === 32'h13111D7F &&
            dut_key_schedule.key_rounds[10][1] === 32'hE3944A17 &&
            dut_key_schedule.key_rounds[10][2] === 32'hF307A78B &&
            dut_key_schedule.key_rounds[10][3] === 32'h4D2B30C5
        )
        else $error("FAIL Round Key 10");

        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "FAIL: Testbench Timed Out");    
    end
endmodule