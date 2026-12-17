 /*ECE 8903: FPGA Design and Verification
AES Pipeline: Takes the Key and Data, Pipelined, and then outputs
    Modified: Added TLast and Valid/Ready Outputs since the Sync FIFO Output and DMA Require
              Accomodated Backpressure into the System
              Removed AES Flags from the RTL and set to the Output
              */
`timescale 1ns / 1ps
module aes_core(
    input logic sys_clk,
    input logic sys_rst_n,
    input logic key_ready,
    input logic [31:0] key_rounds [0:10][0:3],

    input logic sync_in_fifo_tlast, //From DMA MM2S
    input logic sync_in_fifo_valid,
    input logic sync_out_fifo_ready,
    input logic [127:0] aes_data_in, //Brought by Synch FIFO (DMA Pipeline)
    output logic [127:0] aes_data_out, //Bring into Synch FIFO (DMA Pipeline)

    output logic sync_out_fifo_tlast, //To DMA S2MM
    output logic sync_in_fifo_ready,
    output logic sync_out_fifo_valid

    // output logic aes_done //Indicate that the Ciphertext is ready for FIFO
    // output logic aes_invalid
);
    import aes_pkg::*;
    typedef logic [7:0] state_t [4][4];
    typedef logic [7:0] key_t [4][4];
    typedef logic [7:0] byte_t;

    /*Pipeline Signal Declarations*/
    //Data (State) Outputs for Each Round
    state_t state_0;
    state_t data_round_0, data_round_1, data_round_2, data_round_3, data_round_4, data_round_5;
    state_t data_round_6, data_round_7, data_round_8, data_round_9, data_round_10;

    //Round Keys for Each Round
    key_t key_rounds_0, key_rounds_1, key_rounds_2, key_rounds_3, key_rounds_4, key_rounds_5;
    key_t key_rounds_6, key_rounds_7, key_rounds_8, key_rounds_9, key_rounds_10;

    /*Signals for Backpressure Accomodation:
        Hold: Universal, stalls the entire pipeline if Valid is not HIGH
        Sync In FIFO Ready: When we are NOT Holding and Key Ready is HIGH
        Sync Out FIFO Valid: When the Final Computation is Valid, signal that the output is Valid
    */
    logic hold;
    logic go;
    logic aes_done;
    // logic aes_invalid;

    assign hold = sync_out_fifo_valid && ~sync_out_fifo_ready; //Output Interface: Can we let Data pass?
    assign go = sync_in_fifo_valid && sync_in_fifo_ready; //Input Inteface: Should we Input Data?

    assign sync_in_fifo_ready  = ~hold && key_ready;
    assign sync_out_fifo_valid = aes_done;

    always_comb begin
        if (~key_ready) begin
            key_rounds_0 = clear_key(key_rounds_0);
            key_rounds_1 = clear_key(key_rounds_1);
            key_rounds_2 = clear_key(key_rounds_2);
            key_rounds_3 = clear_key(key_rounds_3);
            key_rounds_4 = clear_key(key_rounds_4);
            key_rounds_5 = clear_key(key_rounds_5);
            key_rounds_6 = clear_key(key_rounds_6);
            key_rounds_7 = clear_key(key_rounds_7);
            key_rounds_8 = clear_key(key_rounds_8);
            key_rounds_9 = clear_key(key_rounds_9);
            key_rounds_10 = clear_key(key_rounds_10);
        end else begin
            key_rounds_0  = fourb_to_1b(key_rounds, 0);
            key_rounds_1  = fourb_to_1b(key_rounds, 1);
            key_rounds_2  = fourb_to_1b(key_rounds, 2);
            key_rounds_3  = fourb_to_1b(key_rounds, 3);
            key_rounds_4  = fourb_to_1b(key_rounds, 4);
            key_rounds_5  = fourb_to_1b(key_rounds, 5);
            key_rounds_6  = fourb_to_1b(key_rounds, 6);
            key_rounds_7  = fourb_to_1b(key_rounds, 7);
            key_rounds_8  = fourb_to_1b(key_rounds, 8);
            key_rounds_9  = fourb_to_1b(key_rounds, 9);
            key_rounds_10 = fourb_to_1b(key_rounds, 10);
        end
    end

    /*Round 0*/
    /*Convert the Data into a Matrix*/
    always_comb begin
        if (sync_in_fifo_valid) begin
            state_0 [0][0] = aes_data_in[127:120];
            state_0 [1][0] = aes_data_in[119:112];
            state_0 [2][0] = aes_data_in[111:104];
            state_0 [3][0] = aes_data_in[103:96];

            state_0 [0][1] = aes_data_in[95:88];
            state_0 [1][1] = aes_data_in[87:80];
            state_0 [2][1] = aes_data_in[79:72];
            state_0 [3][1] = aes_data_in[71:64];

            state_0 [0][2] = aes_data_in[63:56];
            state_0 [1][2] = aes_data_in[55:48];
            state_0 [2][2] = aes_data_in[47:40];
            state_0 [3][2] = aes_data_in[39:32];

            state_0 [0][3] = aes_data_in[31:24];
            state_0 [1][3] = aes_data_in[23:16];
            state_0 [2][3] = aes_data_in[15:8];
            state_0 [3][3] = aes_data_in[7:0];
        end else begin
            for (int i = 0; i < 4; i++) begin //Inferred latches one-off, fixed
                for (int j = 0; j < 4; j++) begin
                    state_0[j][i] = 8'b0; 
                end
            end
        end
    end
    
    logic valid_r1, valid_r2, valid_r3, valid_r4, valid_r5;
    logic valid_r6, valid_r7, valid_r8, valid_r9, valid_r10;

    //Adding tlast for propegation
    logic tlast_r1, tlast_r2, tlast_r3, tlast_r4, tlast_r5;
    logic tlast_r6, tlast_r7, tlast_r8, tlast_r9, tlast_r10;

    // Round 1: Initial AddRoundKey
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_0 <= clear_data(data_round_0);
            valid_r1 <= 1'b0;
            tlast_r1 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_0 <= data_round_0;
                valid_r1 <= valid_r1;
                tlast_r1 <= tlast_r1;
            end else if (go) begin
                data_round_0 <= AddRoundKey(state_0, key_rounds_0);
                valid_r1 <= 1'b1;
                tlast_r1 <= sync_in_fifo_tlast;
            end else begin
                valid_r1 <= 1'b0;
                tlast_r1 <= 1'b0;
            end
        end
    end

    // Round 2
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_1 <= clear_data(data_round_1);
            valid_r2 <= 1'b0;
            tlast_r2 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_1 <= data_round_1;
                valid_r2 <= valid_r2;
                tlast_r2 <= tlast_r2;
            end else if (valid_r1) begin
                data_round_1 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_0))), key_rounds_1);
                valid_r2 <= 1'b1;
                tlast_r2 <= tlast_r1;
            end else begin
                valid_r2 <= 1'b0;
                tlast_r2 <= 1'b0;
            end
        end
    end

    // Round 3
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_2 <= clear_data(data_round_2);
            valid_r3 <= 1'b0;
            tlast_r3 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_2 <= data_round_2;
                valid_r3 <= valid_r3;
                tlast_r3 <= tlast_r3;
            end else if (valid_r2) begin
                data_round_2 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_1))), key_rounds_2);
                valid_r3 <= 1'b1;
                tlast_r3 <= tlast_r2;
            end else begin
                valid_r3 <= 1'b0;
                tlast_r3 <= 1'b0;
            end
        end
    end

    // Round 4
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_3 <= clear_data(data_round_3);
            valid_r4 <= 1'b0;
            tlast_r4 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_3 <= data_round_3;
                valid_r4 <= valid_r4;
                tlast_r4 <= tlast_r4;
            end else if (valid_r3) begin
                data_round_3 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_2))), key_rounds_3);
                valid_r4 <= 1'b1;
                tlast_r4 <= tlast_r3;
            end else begin
                valid_r4 <= 1'b0;
                tlast_r4 <= 1'b0;
            end
        end
    end

    // Round 5
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_4 <= clear_data(data_round_4);
            valid_r5 <= 1'b0;
            tlast_r5 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_4 <= data_round_4;
                valid_r5 <= valid_r5;
                tlast_r5 <= tlast_r5;
            end else if (valid_r4) begin
                data_round_4 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_3))), key_rounds_4);
                valid_r5 <= 1'b1;
                tlast_r5 <= tlast_r4;
            end else begin
                valid_r5 <= 1'b0;
                tlast_r5 <= 1'b0;
            end
        end
    end

    // Round 6
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_5 <= clear_data(data_round_5);
            valid_r6 <= 1'b0;
            tlast_r6 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_5 <= data_round_5;
                valid_r6 <= valid_r6;
                tlast_r6 <= tlast_r6;
            end else if (valid_r5) begin
                data_round_5 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_4))), key_rounds_5);
                valid_r6 <= 1'b1;
                tlast_r6 <= tlast_r5;
            end else begin
                valid_r6 <= 1'b0;
                tlast_r6 <= 1'b0;
            end
        end
    end

    // Round 7
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_6 <= clear_data(data_round_6);
            valid_r7 <= 1'b0;
            tlast_r7 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_6 <= data_round_6;
                valid_r7 <= valid_r7;
                tlast_r7 <= tlast_r7;
            end else if (valid_r6) begin
                data_round_6 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_5))), key_rounds_6);
                valid_r7 <= 1'b1;
                tlast_r7 <= tlast_r6;
            end else begin
                valid_r7 <= 1'b0;
                tlast_r7 <= 1'b0;
            end
        end
    end

    // Round 8
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_7 <= clear_data(data_round_7);
            valid_r8 <= 1'b0;
            tlast_r8 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_7 <= data_round_7;
                valid_r8 <= valid_r8;
                tlast_r8 <= tlast_r8;
            end else if (valid_r7) begin
                data_round_7 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_6))), key_rounds_7);
                valid_r8 <= 1'b1;
                tlast_r8 <= tlast_r7;
            end else begin
                valid_r8 <= 1'b0;
                tlast_r8 <= 1'b0;
            end
        end
    end

    // Round 9
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_8 <= clear_data(data_round_8);
            valid_r9 <= 1'b0;
            tlast_r9 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_8 <= data_round_8;
                valid_r9 <= valid_r9;
                tlast_r9 <= tlast_r9;
            end else if (valid_r8) begin
                data_round_8 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_7))), key_rounds_8);
                valid_r9 <= 1'b1;
                tlast_r9 <= tlast_r8;
            end else begin
                valid_r9 <= 1'b0;
                tlast_r9 <= 1'b0;
            end
        end
    end

    // Round 10
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_9 <= clear_data(data_round_9);
            valid_r10 <= 1'b0;
            tlast_r10 <= 1'b0;
        end else begin
            if (hold) begin
                data_round_9 <= data_round_9;
                valid_r10 <= valid_r10;
                tlast_r10 <= tlast_r10;
            end else if (valid_r9) begin
                data_round_9 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_8))), key_rounds_9);
                valid_r10 <= 1'b1;
                tlast_r10 <= tlast_r9;
            end else begin
                valid_r10 <= 1'b0;
                tlast_r10 <= 1'b0;
            end
        end
    end

    // Final Round: Round 10, without MixColumns
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_10 <= clear_data(data_round_10);
            aes_done      <= 1'b0;
            sync_out_fifo_tlast <= 1'b0;
        end else begin
            if (hold) begin
                data_round_10 <= data_round_10;
                aes_done <= aes_done;
                sync_out_fifo_tlast <= sync_out_fifo_tlast;
            end else if (valid_r10) begin
                data_round_10 <= AddRoundKey(ShiftRows(SubBytes(data_round_9)), key_rounds_10); 
                sync_out_fifo_tlast <= tlast_r10;               
                aes_done <= 1'b1;
            end else begin
                aes_done <= 1'b0;
                sync_out_fifo_tlast <= 1'b0;
            end
        end
    end

    // assign aes_invalid = !(valid_r1 || valid_r2 || valid_r3 || valid_r4 || valid_r5 
    //                     || valid_r5 || valid_r6 || valid_r7 || valid_r8 || valid_r9 || valid_r10
    //                     || aes_done);

    /*Convert the Matrix back into Data*/
    assign aes_data_out[127:120] = data_round_10[0][0];
    assign aes_data_out[119:112] = data_round_10[1][0];
    assign aes_data_out[111:104] = data_round_10[2][0];
    assign aes_data_out[103:96]  = data_round_10[3][0];

    assign aes_data_out[95:88]   = data_round_10[0][1];
    assign aes_data_out[87:80]   = data_round_10[1][1];
    assign aes_data_out[79:72]   = data_round_10[2][1];
    assign aes_data_out[71:64]   = data_round_10[3][1];

    assign aes_data_out[63:56]   = data_round_10[0][2];
    assign aes_data_out[55:48]   = data_round_10[1][2];
    assign aes_data_out[47:40]   = data_round_10[2][2];
    assign aes_data_out[39:32]   = data_round_10[3][2];

    assign aes_data_out[31:24]   = data_round_10[0][3];
    assign aes_data_out[23:16]   = data_round_10[1][3];
    assign aes_data_out[15:8]    = data_round_10[2][3];
    assign aes_data_out[7:0]     = data_round_10[3][3];
        //Add Assertion for Verification

endmodule
