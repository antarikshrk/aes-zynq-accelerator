 /*ECE 8903: FPGA Design and Verification
AES Pipeline: Takes the Key and Data, Pipelined, and then outputs*/
import aes_pkg::*;
module aes_core(
    input logic sys_clk,
    input logic sys_rst_n,
    input logic key_ready,
    input logic [31:0] key_rounds [0:3][0:10],
    input logic sync_in_fifo_valid,
    input logic sync_out_fifo_ready,
    input logic [127:0] aes_data_in, //Brought by Synch FIFO (DMA Pipeline)
    output logic [127:0] aes_data_out, //Bring into Synch FIFO (DMA Pipeline)
    output logic aes_done, //Indicate that the Ciphertext is ready for FIFO
    output logic aes_invalid
);
    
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

    always_comb begin
        if (~key_ready) begin
            assign key_rounds_0  = '{default: '{default: '0}};
            assign key_rounds_1  = '{default: '{default: '0}};
            assign key_rounds_2  = '{default: '{default: '0}};
            assign key_rounds_3  = '{default: '{default: '0}};
            assign key_rounds_4  = '{default: '{default: '0}};
            assign key_rounds_5  = '{default: '{default: '0}};
            assign key_rounds_6  = '{default: '{default: '0}};
            assign key_rounds_7  = '{default: '{default: '0}};
            assign key_rounds_8  = '{default: '{default: '0}};
            assign key_rounds_9  = '{default: '{default: '0}};
            assign key_rounds_10 = '{default: '{default: '0}};
        end else begin
            assign key_rounds_0  = 31b_to_8b(key_rounds[0:3][0]);
            assign key_rounds_1  = 31b_to_8b(key_rounds[0:3][1]);
            assign key_rounds_2  = 31b_to_8b(key_rounds[0:3][2]);
            assign key_rounds_3  = 31b_to_8b(key_rounds[0:3][3]);
            assign key_rounds_4  = 31b_to_8b(key_rounds[0:3][4]);
            assign key_rounds_5  = 31b_to_8b(key_rounds[0:3][5]);
            assign key_rounds_6  = 31b_to_8b(key_rounds[0:3][6]);
            assign key_rounds_7  = 31b_to_8b(key_rounds[0:3][7]);
            assign key_rounds_8  = 31b_to_8b(key_rounds[0:3][8]);
            assign key_rounds_9  = 31b_to_8b(key_rounds[0:3][9]);
            assign key_rounds_10 = 31b_to_8b(key_rounds[0:3][10]);
        end
    end

    /*Round 0*/
    /*Convert the Data into a Matrix*/
    assign state_0 [1][1] = aes_data_in[127:120];
    assign state_0 [2][1] = aes_data_in[119:112];
    assign state_0 [3][1] = aes_data_in[111:104];
    assign state_0 [4][1] = aes_data_in[103:96];

    assign state_0 [1][2] = aes_data_in[95:88];
    assign state_0 [2][2] = aes_data_in[87:80];
    assign state_0 [3][2] = aes_data_in[79:72];
    assign state_0 [4][2] = aes_data_in[71:64];

    assign state_0 [1][3] = aes_data_in[63:56];
    assign state_0 [2][3] = aes_data_in[55:48];
    assign state_0 [3][3] = aes_data_in[47:40];
    assign state_0 [4][3] = aes_data_in[39:32];

    assign state_0 [1][4] = aes_data_in[31:24];
    assign state_0 [2][4] = aes_data_in[23:16];
    assign state_0 [3][4] = aes_data_in[15:8];
    assign state_0 [4][4] = aes_data_in[7:0];

    logic valid_r1, valid_r2, valid_r3, valid_r4, valid_r5;
    logic valid_r6, valid_r7, valid_r8, valid_r9, valid_r10;
    logic aes_invalid;

    // Round 1: Initial AddRoundKey
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_0 <= '{default: '{default: '0}};
            valid_r1 <= 1'b0;
        end else begin
            if (key_ready && sync_in_fifo_valid && sync_out_fifo_ready) begin
                data_round_0 <= AddRoundKey(state_0, key_rounds_0);
                valid_r1 <= 1'b1;
            end else begin
                valid_r1 <= 1'b0;
            end
        end
    end

    // Round 2
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_1 <= '{default: '{default: '0}};
            valid_r2 <= 1'b0;
        end else begin
            if (valid_r1 && sync_out_fifo_ready) begin
                data_round_1 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_0))), key_rounds_1);
                valid_r2 <= 1'b1;
            end else begin
                valid_r2 <= 1'b0;
            end
        end
    end

    // Round 3
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_2 <= '{default: '{default: '0}};
            valid_r3 <= 1'b0;
        end else begin
            if (valid_r2 && sync_out_fifo_ready) begin
                data_round_2 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_1))), key_rounds_2);
                valid_r3 <= 1'b1;
            end else begin
                valid_r3 <= 1'b0;
            end
        end
    end

    // Round 4
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_3 <= '{default: '{default: '0}};
            valid_r4 <= 1'b0;
        end else begin
            if (valid_r3 && sync_out_fifo_ready) begin
                data_round_3 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_2))), key_rounds_3);
                valid_r4 <= 1'b1;
            end else begin
                valid_r4 <= 1'b0;
            end
        end
    end

    // Round 5
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_4 <= '{default: '{default: '0}};
            valid_r5 <= 1'b0;
        end else begin
            if (valid_r4 && sync_out_fifo_ready) begin
                data_round_4 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_3))), key_rounds_4);
                valid_r5 <= 1'b1;
            end else begin
                valid_r5 <= 1'b0;
            end
        end
    end

    // Round 6
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_5 <= '{default: '{default: '0}};
            valid_r6 <= 1'b0;
        end else begin
            if (valid_r5 && sync_out_fifo_ready) begin
                data_round_5 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_4))), key_rounds_5);
                valid_r6 <= 1'b1;
            end else begin
                valid_r6 <= 1'b0;
            end
        end
    end

    // Round 7
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_6 <= '{default: '{default: '0}};
            valid_r7 <= 1'b0;
        end else begin
            if (valid_r6 && sync_out_fifo_ready) begin
                data_round_6 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_5))), key_rounds_6);
                valid_r7 <= 1'b1;
            end else begin
                valid_r7 <= 1'b0;
            end
        end
    end

    // Round 8
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_7 <= '{default: '{default: '0}};
            valid_r8 <= 1'b0;
        end else begin
            if (valid_r7 && sync_out_fifo_ready) begin
                data_round_7 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_6))), key_rounds_7);
                valid_r8 <= 1'b1;
            end else begin
                valid_r8 <= 1'b0;
            end
        end
    end

    // Round 9
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_8 <= '{default: '{default: '0}};
            valid_r9 <= 1'b0;
        end else begin
            if (valid_r8 && sync_out_fifo_ready) begin
                data_round_8 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_7))), key_rounds_8);
                valid_r9 <= 1'b1;
            end else begin
                valid_r9 <= 1'b0;
            end
        end
    end

    // Round 10
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_9 <= '{default: '{default: '0}};
            valid_r10 <= 1'b0;
        end else begin
            if (valid_r9 && sync_out_fifo_ready) begin
                data_round_9 <= AddRoundKey(MixColumns(ShiftRows(SubBytes(data_round_8))), key_rounds_9);
                valid_r10 <= 1'b1;
            end else begin
                valid_r10 <= 1'b0;
            end
        end
    end

    // Final Round: Round 10, without MixColumns
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_10 <= '{default: '{default: '0}};
            aes_done      <= 1'b0;
        end else begin
            if (valid_r10 && sync_out_fifo_ready) begin
                data_round_10 <= AddRoundKey(ShiftRows(SubBytes(data_round_9)), key_rounds_10);
                aes_done <= 1'b1;
            end else begin
                aes_done <= 1'b0;
            end
        end
    end

    // Invalid flag: asserted when a pipeline stage does not contain valid data
    assign aes_invalid = !(valid_r1 && valid_r2 && valid_r3 && valid_r4 && valid_r5 && 
                            valid_r6 && valid_r7 && valid_r8 && valid_r9 && valid_r10);

    /*Convert the Matrix back into Data*/
    assign aes_data_out[127:120] = data_round_10[1][1];
    assign aes_data_out[119:112] = data_round_10[2][1];
    assign aes_data_out[111:104] = data_round_10[3][1];
    assign aes_data_out[103:96]  = data_round_10[4][1];

    assign aes_data_out[95:88]   = data_round_10[1][2];
    assign aes_data_out[87:80]   = data_round_10[2][2];
    assign aes_data_out[79:72]   = data_round_10[3][2];
    assign aes_data_out[71:64]   = data_round_10[4][2];

    assign aes_data_out[63:56]   = data_round_10[1][3];
    assign aes_data_out[55:48]   = data_round_10[2][3];
    assign aes_data_out[47:40]   = data_round_10[3][3];
    assign aes_data_out[39:32]   = data_round_10[4][3];

    assign aes_data_out[31:24]   = data_round_10[1][4];
    assign aes_data_out[23:16]   = data_round_10[2][4];
    assign aes_data_out[15:8]    = data_round_10[3][4];
    assign aes_data_out[7:0]     = data_round_10[4][4];
        //Add Assertion for Verification

endmodule