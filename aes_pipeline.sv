/*ECE 8903: FPGA Design and Verification
AES Pipeline: Takes the Key and Data, Pipelined, and then outputs*/

module aes_core(
    input logic sys_clk,
    input logic sys_rst_n,
    //input logic [31:0] key_in [4][1], -> SENT FROM THE KEY EXPANSION
    input logic aes_start, //Trigger from Streaming Controller
    input logic [127:0] aes_data_in, //Brought by Synch FIFO
    output logic [127:0] aes_data_out, //Bring into Synch FIFO
    output logic aes_done //Indicate that the Ciphertext is ready for FIFO
);
    typedef logic [7:0] state_t [3][3];
    typedef logic [7:0] key_t [3][3];
    typedef logic [7:0] byte_t;
    /*Add Module Instantiations for the SBox and Key Scheduler*/
    logic [31:0] key_vals [3][10];
    rounds_keys key_schedule(
        .key_rounds(key_vals)
    );

    logic [7:0] box_vals [15][15];
    key_schedule rounds (
       .s_box(box_vals)
    );

    /*Pipeline Signal Declarations*/
    //Data (State) Outputs for Each Round
    state_t state_0;
    state_t data_round_0, data_round_1, data_round_2, data_round_3, data_round_4, data_round_5;
    state_t data_round_6, data_round_7, data_round_8, data_round_9, data_round_10;

    //Round Keys for Each Round
    key_t key_rounds_0, key_rounds_1, key_rounds_2, key_rounds_3, key_rounds_4, key_rounds_5;
    key_t key_rounds_6, key_rounds_7, key_rounds_8, key_rounds_9, key_rounds_10;

    assign key_rounds_0  = key_vals[3][0];
    assign key_rounds_1  = key_vals[3][1];
    assign key_rounds_2  = key_vals[3][2];
    assign key_rounds_3  = key_vals[3][3];
    assign key_rounds_4  = key_vals[3][4];
    assign key_rounds_5  = key_vals[3][5];
    assign key_rounds_6  = key_vals[3][6];
    assign key_rounds_7  = key_vals[3][7];
    assign key_rounds_8  = key_vals[3][8];
    assign key_rounds_9  = key_vals[3][9];
    assign key_rounds_10 = key_vals[3][10];


    function automatic state_t AddRoundKey(input state_t state, input key_t key);
        state_t state_out;
        for (int i = 0; i <= 3; i++) begin
            for (int j = 0; j <= 3; j++) begin
                state_out[i][j] = state[i][j] ^ key[i][j];
            end
        end
        return state_out;
    endfunction

    function automatic state_t SubBytes(input state_t state);
        state_t state_out;
        for (int i = 0; i <= 3; i++) begin
            for (int j = 0; j <= 3; j++ ) begin
                state_out[i][j] = box_vals[state[7:4]][state[3:0]];
            end
        end
        return state_out;
    endfunction

    /*ShiftRows:
        First Row unshifted
        Second Row Arithmetic Left Shift by 1
        Third Row: Arithmetic Left Shift by 2
        Fourth Row: Arithmetic Left Shift by 3
    */
    function automatic logic ShiftRows(input state_t state);
        state_t state_out;

        assign state_out[1][0] = state[1][1];
        assign state_out[1][1] = state[1][2];
        assign state_out[1][2] = state[1][3];
        assign state_out[1][3] = state[1][0];

        assign state_out[2][0] = state[2][2];
        assign state_out[2][1] = state[2][3];
        assign state_out[2][2] = state[2][0];
        assign state_out[2][3] = state[2][1];

        assign state_out[3][0] = state[3][3];
        assign state_out[3][1] = state[3][0];
        assign state_out[3][2] = state[3][1];
        assign state_out[3][3] = state[3][2];

        return state_out
    endfunction

    /*MixColumns: 
        Applies the AES Core Matrix and multiplies the inverse so [i][j]*[j][i]
            x01: Byte Remains Unchanged
            x02: Logical left shift by 1. If the Original Byte MSB was 1, the shifted 
                result must also be XORed with 8'h1B (0001 1011 based on AES Polynomial)
            x03: x02 XOR Original Byte
        Create Functions for Multiplying x02 and x03, and apply to Mix Columns
    */
    function automatic byte_t mult2(input byte_t b);
        return {b[6:0], 1'b0} ^ (b[7] ? 8'h1B : 8'h00);
    endfunction

    function automatic byte_t mult3(input byte_t b);
        return mult2(b) ^ b;
    endfunction
    
    function automatic state_t MixColumns(input state_t state);
        state_t state_out;
        for (int i = 0; i <= 3; i++) begin
            state_out[0][i] = (mult2(state[0][i])) ^ (mult3(state[1][i])) ^ state[2][i] ^ state[3][i];
            state_out[1][i] = state[0][i] ^ (mult2(state[1][i])) ^ (mult3(state[2][i])) ^ state[3][i];
            state_out[2][i] = state[0][i] ^ state[1][i] ^ (mult2(state[2][i])) ^ (mult3(state[3][i]));
            state_out[3][i] = (mult3(state[0][i])) ^ state[1][i] ^ state[2][i] ^ (mult2(state[3][i]));
        end
        return state_out;
    endfunction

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

    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_0 <= '{default: '{default: '0}};
            data_round_1 <= '{default: '{default: '0}};
            data_round_2 <= '{default: '{default: '0}};
            data_round_3 <= '{default: '{default: '0}};
            data_round_4 <= '{default: '{default: '0}};
            data_round_5 <= '{default: '{default: '0}};
            data_round_6 <= '{default: '{default: '0}};
            data_round_7 <= '{default: '{default: '0}};
            data_round_8 <= '{default: '{default: '0}};
            data_round_9 <= '{default: '{default: '0}};
        end else begin
            data_round_0 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(state_0,      key_rounds_0))));
            data_round_1 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_0, key_rounds_1))));
            data_round_2 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_1, key_rounds_2))));
            data_round_3 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_2, key_rounds_3))));
            data_round_4 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_3, key_rounds_4))));
            data_round_5 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_4, key_rounds_5))));
            data_round_6 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_5, key_rounds_6))));
            data_round_7 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_6, key_rounds_7))));
            data_round_8 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_7, key_rounds_8))));
            data_round_9 <= MixColumns(ShiftRows(SubBytes(AddRoundKey(data_round_8, key_rounds_9))));
        end
    end

    // Round 10 (final): no MixColumns
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            data_round_10 <= '{default: '{default: '0}};
            aes_done      <= 1'b0;
        end else begin
            data_round_10 <= ShiftRows(SubBytes(AddRoundKey(data_round_9, key_rounds_10)));
            aes_done      <= 1'b1; // May need to fix
        end
    end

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