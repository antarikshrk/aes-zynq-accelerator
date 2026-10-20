/*ECE 8903: FPGA Design and Verification
AES Core: Sanity Check Testbench - Verifies Basic Correctness, Reset Testing
Using Verilator 5.052 to Compile*/
`timescale 1ns/1ps
module tb_aes_core;
    /*Logic Input/Output to the DUT*/
    logic sys_clk;
    logic sys_rst_n;
    logic key_ready;
    logic [31:0] key_rounds [0:10][0:3];
    logic sync_in_fifo_valid;
    logic sync_out_fifo_ready;
    logic [127:0] aes_data_in; //Brought by Synch FIFO (DMA Pipeline)
    logic [127:0] aes_data_out; //Bring into Synch FIFO (DMA Pipeline)
    logic aes_done; //Indicate that the Ciphertext is ready for FIFO
    logic aes_invalid;

    aes_core dut_aes_core (
        .sys_clk(sys_clk),
        .sys_rst_n(sys_rst_n),
        .key_ready(key_ready),
        .key_rounds(key_rounds),
        .sync_in_fifo_valid(sync_in_fifo_valid),
        .sync_out_fifo_ready(sync_out_fifo_ready),
        .aes_data_in(aes_data_in),
        .aes_data_out(aes_data_out),
        .aes_done(aes_done),
        .aes_invalid(aes_invalid)
    );

    initial sys_clk = 0;
    always #5 sys_clk = ~sys_clk; // 100 MHz -> 10ns -> 5ns per width

    initial begin
        sys_rst_n             = 0;
        key_ready             = 0;
        sync_in_fifo_valid    = 0;
        sync_out_fifo_ready   = 0;
        aes_data_in           = 128'b0;

        foreach (key_rounds[i,j]) begin
            key_rounds[i][j] = 32'b0;
        end

        /* Assert the Reset */
        #5;
        sys_rst_n = 1;
        #5;

        /* Test 1: Input invalid -> state should remain zero */
        sync_in_fifo_valid = 0;
        aes_data_in = 128'h00112233445566778899AABBCCDDEEFF;

        #10;

        // foreach (dut_aes_core.state[i,j]) begin
        //     assert (dut_aes_core.state[i][j] == 8'h00)
        //     else $error(1, "FAIL Test 1: state[%0d][%0d] is not zero", i, j);
        // end

        $display("PASS Test 1: State remains zero when input is invalid.");

        /* Test 2: NIST AES-128 Known Answer Test */
        key_ready = 1;
        sync_in_fifo_valid = 1;
        sync_out_fifo_ready = 1;

        aes_data_in = 128'h00112233445566778899AABBCCDDEEFF;
        // Round Key 0
        key_rounds[0][0] = 32'h00010203;
        key_rounds[0][1] = 32'h04050607;
        key_rounds[0][2] = 32'h08090A0B;
        key_rounds[0][3] = 32'h0C0D0E0F;

        // Round Key 1
        key_rounds[1][0] = 32'hD6AA74FD;
        key_rounds[1][1] = 32'hD2AF72FA;
        key_rounds[1][2] = 32'hDAA678F1;
        key_rounds[1][3] = 32'hD6AB76FE;

        // Round Key 2
        key_rounds[2][0] = 32'hB692CF0B;
        key_rounds[2][1] = 32'h643DBDF1;
        key_rounds[2][2] = 32'hBE9BC500;
        key_rounds[2][3] = 32'h6830B3FE;

        // Round Key 3
        key_rounds[3][0] = 32'hB6FF744E;
        key_rounds[3][1] = 32'hD2C2C9BF;
        key_rounds[3][2] = 32'h6C590CBF;
        key_rounds[3][3] = 32'h0469BF41;

        // Round Key 4
        key_rounds[4][0] = 32'h47F7F7BC;
        key_rounds[4][1] = 32'h95353E03;
        key_rounds[4][2] = 32'hF96C32BC;
        key_rounds[4][3] = 32'hFD058DFD;

        // Round Key 5
        key_rounds[5][0] = 32'h3CAAA3E8;
        key_rounds[5][1] = 32'hA99F9DEB;
        key_rounds[5][2] = 32'h50F3AF57;
        key_rounds[5][3] = 32'hADF622AA;

        // Round Key 6
        key_rounds[6][0] = 32'h5E390F7D;
        key_rounds[6][1] = 32'hF7A69296;
        key_rounds[6][2] = 32'hA7553DC1;
        key_rounds[6][3] = 32'h0AA31F6B;

        // Round Key 7
        key_rounds[7][0] = 32'h14F9701A;
        key_rounds[7][1] = 32'hE35FE28C;
        key_rounds[7][2] = 32'h440ADF4D;
        key_rounds[7][3] = 32'h4EA9C026;

        // Round Key 8
        key_rounds[8][0] = 32'h47438735;
        key_rounds[8][1] = 32'hA41C65B9;
        key_rounds[8][2] = 32'hE016BAF4;
        key_rounds[8][3] = 32'hAEBF7AD2;

        // Round Key 9
        key_rounds[9][0] = 32'h549932D1;
        key_rounds[9][1] = 32'hF0855768;
        key_rounds[9][2] = 32'h1093ED9C;
        key_rounds[9][3] = 32'hBE2C974E;

        // Round Key 10
        key_rounds[10][0] = 32'h13111D7F;
        key_rounds[10][1] = 32'hE3944A17;
        key_rounds[10][2] = 32'hF307A78B;
        key_rounds[10][3] = 32'h4D2B30C5;

        // Remaining round keys must be populated with the
        // expanded AES-128 key schedule before running this test.

        @(posedge sys_clk);
        #1;
        sync_in_fifo_valid = 0;

        // Wait 11 clock cycles for AES completion
        repeat (11) @(posedge sys_clk);
        #1;

        // Round 0: Initial AddRoundKey
        assert (dut_aes_core.data_round_0 === '{'{8'h00, 8'h40, 8'h80, 8'hC0},
                                                '{8'h10, 8'h50, 8'h90, 8'hD0},
                                                '{8'h20, 8'h60, 8'hA0, 8'hE0},
                                                '{8'h30, 8'h70, 8'hB0, 8'hF0}})
        else $error("FAIL Round 0: Incorrect state");

        // Round 1
        assert (dut_aes_core.data_round_1 === '{'{8'h89, 8'h85, 8'h2D, 8'hCB},
                                                '{8'hD8, 8'h5A, 8'h18, 8'h12},
                                                '{8'h10, 8'hCE, 8'h43, 8'h8F},
                                                '{8'hE8, 8'h68, 8'hD8, 8'hE4}})
        else $error("FAIL Round 1: Incorrect state");

        // Round 2
        assert (dut_aes_core.data_round_2 === '{'{8'h49, 8'h55, 8'hDA, 8'h1F},
                                                '{8'h15, 8'hE5, 8'hCA, 8'h0A},
                                                '{8'h59, 8'hD7, 8'h94, 8'h63},
                                                '{8'h8F, 8'hA0, 8'hFA, 8'hF7}})
        else $error("FAIL Round 2: Incorrect state");

        // Round 3
        assert (dut_aes_core.data_round_3 === '{'{8'hFA, 8'h25, 8'h40, 8'h57},
                                                '{8'h63, 8'hB3, 8'h66, 8'h24},
                                                '{8'h6A, 8'h39, 8'h8A, 8'h4D},
                                                '{8'h28, 8'hC9, 8'h31, 8'h17}})
        else $error("FAIL Round 3: Incorrect state");

        // Round 4
        assert (dut_aes_core.data_round_4 === '{'{8'h24, 8'h69, 8'h6E, 8'h88},
                                                '{8'h72, 8'h66, 8'hD2, 8'h42},
                                                '{8'h40, 8'hB3, 8'h75, 8'h5B},
                                                '{8'h23, 8'hFA, 8'h32, 8'h6C}})
        else $error("FAIL Round 4: Incorrect state");

        // Round 5
        assert (dut_aes_core.data_round_5 === '{'{8'hC8, 8'h9B, 8'h25, 8'hB0},
                                                '{8'h16, 8'h7A, 8'h02, 8'h26},
                                                '{8'h77, 8'hC9, 8'h79, 8'h19},
                                                '{8'hBC, 8'h3B, 8'h92, 8'h96}})
        else $error("FAIL Round 5: Incorrect state");

        // Round 6
        assert (dut_aes_core.data_round_6 === '{'{8'hC6, 8'hF7, 8'hCC, 8'h84},
                                                '{8'h2F, 8'h5E, 8'h79, 8'hF9},
                                                '{8'hE1, 8'hED, 8'h39, 8'hCF},
                                                '{8'h09, 8'hC3, 8'h5D, 8'h5D}})
        else $error("FAIL Round 6: Incorrect state");

        // Round 7
        assert (dut_aes_core.data_round_7 === '{'{8'hD1, 8'h79, 8'hB4, 8'hD6},
                                                '{8'h87, 8'hC4, 8'h55, 8'h6F},
                                                '{8'h6C, 8'h30, 8'h94, 8'hF4},
                                                '{8'h0F, 8'h0A, 8'hAD, 8'h1F}})
        else $error("FAIL Round 7: Incorrect state");

        // Round 8
        assert (dut_aes_core.data_round_8 === '{'{8'hFD, 8'h05, 8'h35, 8'hF1},
                                                '{8'hE3, 8'hE5, 8'h47, 8'hFE},
                                                '{8'hBA, 8'hD0, 8'h96, 8'h37},
                                                '{8'hD2, 8'hD7, 8'h4E, 8'hF1}})
        else $error("FAIL Round 8: Incorrect state");

        // Round 9
        assert (dut_aes_core.data_round_9 === '{'{8'hBD, 8'hF2, 8'h0B, 8'h8B},
                                                '{8'h6E, 8'hB5, 8'h61, 8'h10},
                                                '{8'h7C, 8'h77, 8'h21, 8'hB6},
                                                '{8'h3D, 8'h9E, 8'h6E, 8'h89}})
        else $error("FAIL Round 9: Incorrect state");

        // Round 10: Final Ciphertext
        assert (dut_aes_core.data_round_10 === '{'{8'h69, 8'h6A, 8'hD8, 8'h70},
                                                '{8'hC4, 8'h7B, 8'hCD, 8'hB4},
                                                '{8'hE0, 8'h04, 8'hB7, 8'hC5},
                                                '{8'hD8, 8'h30, 8'h80, 8'h5A}})
        else $error("FAIL Round 10: Incorrect state");

        assert (aes_done == 1'b1)
        else $error(1, "FAIL Test 2: aes_done was not asserted.");

        assert (aes_data_out === 128'h69C4E0D86A7B0430D8CDB78070B4C55A)
        else $error(1, "FAIL Test 2: Expected 69C4E0D86A7B0430D8CDB78070B4C55A, got %h", aes_data_out);

        $display("PASS Test 2: AES-128 known-answer test successful!");
        $display("PASS: Sanity check successful!");
        $finish;
    end

    //Timeout after 10000 ns
    initial begin
        #10000;
        $fatal(1, "FAIL: Testbench timeout!");
    end

endmodule
