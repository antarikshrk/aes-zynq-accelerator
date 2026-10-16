
/*ECE 8903: FPGA Design and Verification
AES Pipeline: Takes the Key and Data, Pipelined, and then outputs*/

module aes_core(
    input logic sys_clk,
    input logic sys_rst_n,
    //input logic [31:0] key_in [4][1], -> SENT FROM THE KEY EXPANSION
    input logic key_valid, //ADDED
    input logic aes_start, //Trigger from Streaming Controller
    input logic [127:0] aes_data_in, //Brought by Synch FIFO
    output logic [127:0] aes_data_out, //Bring into Synch FIFO
    output logic aes_done //Indicate that the Ciphertext is ready for FIFO
);

    typedef logic [7:0] state_t [0:3][0:3];
    typedef logic [7:0] key_t [0:3][0:3];
    typedef logic [7:0] byte_t;

    /*Add Module Instantiations for the SBox and Key Scheduler*/
    // Assumption: key_vals[round][word], four 32-bit words per round.
    logic [31:0] key_vals [0:10][0:3];

    rounds_keys key_schedule(
        .key_rounds(key_vals)
    );

    /*Pipeline Signal Declarations*/
    // Data (State) Outputs for Each Round
    state_t state_0;
    state_t data_round_0, data_round_1, data_round_2;
    state_t data_round_3, data_round_4, data_round_5;
    state_t data_round_6, data_round_7, data_round_8;
    state_t data_round_9, data_round_10;

    // Round Keys for Each Round
    key_t key_rounds_0, key_rounds_1, key_rounds_2;
    key_t key_rounds_3, key_rounds_4, key_rounds_5;
    key_t key_rounds_6, key_rounds_7, key_rounds_8;
    key_t key_rounds_9, key_rounds_10;

    // Convert four 32-bit words into the AES state matrix.
    // Each word represents one AES column, MSB byte first.
    function automatic key_t unpack_key(
        input logic [31:0] words [0:3]
    );
        key_t key;

        for (int c = 0; c < 4; c++) begin
            for (int r = 0; r < 4; r++) begin
                key[r][c] = words[c][31 - (8*r) -: 8];
            end
        end

        return key;
    endfunction

    assign key_rounds_0  = unpack_key(key_vals[0]);
    assign key_rounds_1  = unpack_key(key_vals[1]);
    assign key_rounds_2  = unpack_key(key_vals[2]);
    assign key_rounds_3  = unpack_key(key_vals[3]);
    assign key_rounds_4  = unpack_key(key_vals[4]);
    assign key_rounds_5  = unpack_key(key_vals[5]);
    assign key_rounds_6  = unpack_key(key_vals[6]);
    assign key_rounds_7  = unpack_key(key_vals[7]);
    assign key_rounds_8  = unpack_key(key_vals[8]);
    assign key_rounds_9  = unpack_key(key_vals[9]);
    assign key_rounds_10 = unpack_key(key_vals[10]);

    /* AES S-box
       Multiplicative inverse in GF(2^8), followed by the
       AES affine transformation. This avoids an uninitialized
       lookup table, but is not optimized for FPGA timing.
    */
    function automatic byte_t gf_mul(input byte_t a, input byte_t b);
        byte_t x;
        byte_t y;
        byte_t result;

        x = a;
        y = b;
        result = 8'h00;

        for (int i = 0; i < 8; i++) begin
            if (y[0])
                result = result ^ x;

            x = {x[6:0], 1'b0}
                ^ (x[7] ? 8'h1B : 8'h00);
            y = y >> 1;
        end

        return result;
    endfunction

    function automatic byte_t gf_pow(
        input byte_t a,
        input integer exponent
    );
        byte_t result;
        byte_t base;

        result = 8'h01;
        base = a;

        for (int i = 0; i < 8; i++) begin
            if ((exponent >> i) & 1)
                result = gf_mul(result, base);

            base = gf_mul(base, base);
        end

        return result;
    endfunction

    function automatic byte_t aes_sbox(input byte_t a);
        byte_t x;

        x = gf_pow(a, 254);

        return x
             ^ {x[6:0], x[7]}
             ^ {x[5:0], x[7:6]}
             ^ {x[4:0], x[7:5]}
             ^ {x[3:0], x[7:4]}
             ^ 8'h63;
    endfunction

    function automatic state_t AddRoundKey(
        input state_t state,
        input key_t key
    );
        state_t state_out;

        for (int i = 0; i < 4; i++) begin
            for (int j = 0; j < 4; j++) begin
                state_out[i][j] = state[i][j] ^ key[i][j];
            end
        end

        return state_out;
    endfunction

    function automatic state_t SubBytes(input state_t state);
        state_t state_out;

        for (int i = 0; i < 4; i++) begin
            for (int j = 0; j < 4; j++) begin
                state_out[i][j] = aes_sbox(state[i][j]);
            end
        end

        return state_out;
    endfunction

    /*ShiftRows:
        First Row unshifted
        Second Row: Left Shift by 1
        Third Row: Left Shift by 2
        Fourth Row: Left Shift by 3
    */
    function automatic state_t ShiftRows(input state_t state);
        state_t state_out;

        for (int i = 0; i < 4; i++) begin
            for (int j = 0; j < 4; j++) begin
                state_out[i][j] = state[i][(j + i) % 4];
            end
        end

        return state_out;
    endfunction

    /*MixColumns:
        Multiplies the fixed matrix in GF(2^8).
        x01: Byte remains unchanged
        x02: Logical left shift by 1. If the original byte MSB
             was 1, XOR the shifted result with 8'h1B.
        x03: x02 XOR original byte.
    */
    function automatic byte_t mult2(input byte_t b);
        return {b[6:0], 1'b0}
             ^ (b[7] ? 8'h1B : 8'h00);
    endfunction

    function automatic byte_t mult3(input byte_t b);
        return mult2(b) ^ b;
    endfunction

    function automatic state_t MixColumns(input state_t state);
        state_t state_out;

        for (int i = 0; i < 4; i++) begin
            state_out[0][i] =
                mult2(state[0][i]) ^ mult3(state[1][i])
                ^ state[2][i] ^ state[3][i];

            state_out[1][i] =
                state[0][i] ^ mult2(state[1][i])
                ^ mult3(state[2][i]) ^ state[3][i];

            state_out[2][i] =
                state[0][i] ^ state[1][i]
                ^ mult2(state[2][i]) ^ mult3(state[3][i]);

            state_out[3][i] =
                mult3(state[0][i]) ^ state[1][i]
                ^ state[2][i] ^ mult2(state[3][i]);
        end

        return state_out;
    endfunction

    /*Round 0*/
    /*Convert the Data into a Matrix
      AES state is indexed [row][column], from [0:3][0:3].
      Input bytes are loaded in column-major order.
    */
    always_comb begin
        state_0 = unpack_state(aes_data_in);
    end

    function automatic state_t unpack_state(input logic [127:0] data);
        state_t s;

        for (int c = 0; c < 4; c++) begin
            for (int r = 0; r < 4; r++) begin
                s[r][c] = data[127 - (32*c) - (8*r) -: 8];
            end
        end

        return s;
    endfunction

    // Track valid transactions through the 11 registered stages.
    logic [10:0] valid_pipe;

    always_ff @(posedge sys_clk) begin
        if (!sys_rst_n) begin
            data_round_0  <= '{default: '{default: 8'h00}};
            data_round_1  <= '{default: '{default: 8'h00}};
            data_round_2  <= '{default: '{default: 8'h00}};
            data_round_3  <= '{default: '{default: 8'h00}};
            data_round_4  <= '{default: '{default: 8'h00}};
            data_round_5  <= '{default: '{default: 8'h00}};
            data_round_6  <= '{default: '{default: 8'h00}};
            data_round_7  <= '{default: '{default: 8'h00}};
            data_round_8  <= '{default: '{default: 8'h00}};
            data_round_9  <= '{default: '{default: 8'h00}};
            data_round_10 <= '{default: '{default: 8'h00}};
            valid_pipe    <= '0;
        end
        else begin
            valid_pipe[0] <= aes_start && key_valid;

            for (int p = 1; p < 11; p++) begin
                valid_pipe[p] <= valid_pipe[p-1];
            end

            data_round_0 <= AddRoundKey(state_0, key_rounds_0);

            data_round_1 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_0))),
                key_rounds_1
            );

            data_round_2 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_1))),
                key_rounds_2
            );

            data_round_3 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_2))),
                key_rounds_3
            );

            data_round_4 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_3))),
                key_rounds_4
            );

            data_round_5 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_4))),
                key_rounds_5
            );

            data_round_6 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_5))),
                key_rounds_6
            );

            data_round_7 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_6))),
                key_rounds_7
            );

            data_round_8 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_7))),
                key_rounds_8
            );

            data_round_9 <= AddRoundKey(
                MixColumns(ShiftRows(SubBytes(data_round_8))),
                key_rounds_9
            );

            // Round 10 (final): no MixColumns
            data_round_10 <= AddRoundKey(
                ShiftRows(SubBytes(data_round_9)),
                key_rounds_10
            );
        end
    end

    /*Convert the Matrix back into Data*/
    function automatic logic [127:0] pack_state(input state_t state);
        logic [127:0] data;

        data = '0;

        for (int c = 0; c < 4; c++) begin
            for (int r = 0; r < 4; r++) begin
                data[127 - (32*c) - (8*r) -: 8] = state[r][c];
            end
        end

        return data;
    endfunction

    assign aes_data_out = pack_state(data_round_10);
    assign aes_done = valid_pipe[10];

    // Add assertions for verification.

endmodule
