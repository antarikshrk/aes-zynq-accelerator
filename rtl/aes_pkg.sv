/*ECE 8903: FPGA Design and Verification
AES Package: Contains all LUT ROMs, Helper Functions, and Matrix Functions
*/
`timescale 1ns / 1ps
package aes_pkg;

    /*LUT ROMs:*/
    /*SBox:
        Implements the Rijndael Substitution Box.
        Replaced design with LUT-Based ROM (localparam) rather than
        array (assign) to remove routing congestion. To accommodate,
        added a helper function (sbox_lookup) to index into it.*/

        function automatic logic [7:0] sbox_lookup(input logic [7:0] addr);
        case (addr)
            8'h00: sbox_lookup = 8'h63; 8'h01: sbox_lookup = 8'h7c; 8'h02: sbox_lookup = 8'h77; 8'h03: sbox_lookup = 8'h7b;
            8'h04: sbox_lookup = 8'hf2; 8'h05: sbox_lookup = 8'h6b; 8'h06: sbox_lookup = 8'h6f; 8'h07: sbox_lookup = 8'hc5;
            8'h08: sbox_lookup = 8'h30; 8'h09: sbox_lookup = 8'h01; 8'h0a: sbox_lookup = 8'h67; 8'h0b: sbox_lookup = 8'h2b;
            8'h0c: sbox_lookup = 8'hfe; 8'h0d: sbox_lookup = 8'hd7; 8'h0e: sbox_lookup = 8'hab; 8'h0f: sbox_lookup = 8'h76;
            8'h10: sbox_lookup = 8'hca; 8'h11: sbox_lookup = 8'h82; 8'h12: sbox_lookup = 8'hc9; 8'h13: sbox_lookup = 8'h7d;
            8'h14: sbox_lookup = 8'hfa; 8'h15: sbox_lookup = 8'h59; 8'h16: sbox_lookup = 8'h47; 8'h17: sbox_lookup = 8'hf0;
            8'h18: sbox_lookup = 8'had; 8'h19: sbox_lookup = 8'hd4; 8'h1a: sbox_lookup = 8'ha2; 8'h1b: sbox_lookup = 8'haf;
            8'h1c: sbox_lookup = 8'h9c; 8'h1d: sbox_lookup = 8'ha4; 8'h1e: sbox_lookup = 8'h72; 8'h1f: sbox_lookup = 8'hc0;
            8'h20: sbox_lookup = 8'hb7; 8'h21: sbox_lookup = 8'hfd; 8'h22: sbox_lookup = 8'h93; 8'h23: sbox_lookup = 8'h26;
            8'h24: sbox_lookup = 8'h36; 8'h25: sbox_lookup = 8'h3f; 8'h26: sbox_lookup = 8'hf7; 8'h27: sbox_lookup = 8'hcc;
            8'h28: sbox_lookup = 8'h34; 8'h29: sbox_lookup = 8'ha5; 8'h2a: sbox_lookup = 8'he5; 8'h2b: sbox_lookup = 8'hf1;
            8'h2c: sbox_lookup = 8'h71; 8'h2d: sbox_lookup = 8'hd8; 8'h2e: sbox_lookup = 8'h31; 8'h2f: sbox_lookup = 8'h15;
            8'h30: sbox_lookup = 8'h04; 8'h31: sbox_lookup = 8'hc7; 8'h32: sbox_lookup = 8'h23; 8'h33: sbox_lookup = 8'hc3;
            8'h34: sbox_lookup = 8'h18; 8'h35: sbox_lookup = 8'h96; 8'h36: sbox_lookup = 8'h05; 8'h37: sbox_lookup = 8'h9a;
            8'h38: sbox_lookup = 8'h07; 8'h39: sbox_lookup = 8'h12; 8'h3a: sbox_lookup = 8'h80; 8'h3b: sbox_lookup = 8'he2;
            8'h3c: sbox_lookup = 8'heb; 8'h3d: sbox_lookup = 8'h27; 8'h3e: sbox_lookup = 8'hb2; 8'h3f: sbox_lookup = 8'h75;
            8'h40: sbox_lookup = 8'h09; 8'h41: sbox_lookup = 8'h83; 8'h42: sbox_lookup = 8'h2c; 8'h43: sbox_lookup = 8'h1a;
            8'h44: sbox_lookup = 8'h1b; 8'h45: sbox_lookup = 8'h6e; 8'h46: sbox_lookup = 8'h5a; 8'h47: sbox_lookup = 8'ha0;
            8'h48: sbox_lookup = 8'h52; 8'h49: sbox_lookup = 8'h3b; 8'h4a: sbox_lookup = 8'hd6; 8'h4b: sbox_lookup = 8'hb3;
            8'h4c: sbox_lookup = 8'h29; 8'h4d: sbox_lookup = 8'he3; 8'h4e: sbox_lookup = 8'h2f; 8'h4f: sbox_lookup = 8'h84;
            8'h50: sbox_lookup = 8'h53; 8'h51: sbox_lookup = 8'hd1; 8'h52: sbox_lookup = 8'h00; 8'h53: sbox_lookup = 8'hed;
            8'h54: sbox_lookup = 8'h20; 8'h55: sbox_lookup = 8'hfc; 8'h56: sbox_lookup = 8'hb1; 8'h57: sbox_lookup = 8'h5b;
            8'h58: sbox_lookup = 8'h6a; 8'h59: sbox_lookup = 8'hcb; 8'h5a: sbox_lookup = 8'hbe; 8'h5b: sbox_lookup = 8'h39;
            8'h5c: sbox_lookup = 8'h4a; 8'h5d: sbox_lookup = 8'h4c; 8'h5e: sbox_lookup = 8'h58; 8'h5f: sbox_lookup = 8'hcf;
            8'h60: sbox_lookup = 8'hd0; 8'h61: sbox_lookup = 8'hef; 8'h62: sbox_lookup = 8'haa; 8'h63: sbox_lookup = 8'hfb;
            8'h64: sbox_lookup = 8'h43; 8'h65: sbox_lookup = 8'h4d; 8'h66: sbox_lookup = 8'h33; 8'h67: sbox_lookup = 8'h85;
            8'h68: sbox_lookup = 8'h45; 8'h69: sbox_lookup = 8'hf9; 8'h6a: sbox_lookup = 8'h02; 8'h6b: sbox_lookup = 8'h7f;
            8'h6c: sbox_lookup = 8'h50; 8'h6d: sbox_lookup = 8'h3c; 8'h6e: sbox_lookup = 8'h9f; 8'h6f: sbox_lookup = 8'ha8;
            8'h70: sbox_lookup = 8'h51; 8'h71: sbox_lookup = 8'ha3; 8'h72: sbox_lookup = 8'h40; 8'h73: sbox_lookup = 8'h8f;
            8'h74: sbox_lookup = 8'h92; 8'h75: sbox_lookup = 8'h9d; 8'h76: sbox_lookup = 8'h38; 8'h77: sbox_lookup = 8'hf5;
            8'h78: sbox_lookup = 8'hbc; 8'h79: sbox_lookup = 8'hb6; 8'h7a: sbox_lookup = 8'hda; 8'h7b: sbox_lookup = 8'h21;
            8'h7c: sbox_lookup = 8'h10; 8'h7d: sbox_lookup = 8'hff; 8'h7e: sbox_lookup = 8'hf3; 8'h7f: sbox_lookup = 8'hd2;
            8'h80: sbox_lookup = 8'hcd; 8'h81: sbox_lookup = 8'h0c; 8'h82: sbox_lookup = 8'h13; 8'h83: sbox_lookup = 8'hec;
            8'h84: sbox_lookup = 8'h5f; 8'h85: sbox_lookup = 8'h97; 8'h86: sbox_lookup = 8'h44; 8'h87: sbox_lookup = 8'h17;
            8'h88: sbox_lookup = 8'hc4; 8'h89: sbox_lookup = 8'ha7; 8'h8a: sbox_lookup = 8'h7e; 8'h8b: sbox_lookup = 8'h3d;
            8'h8c: sbox_lookup = 8'h64; 8'h8d: sbox_lookup = 8'h5d; 8'h8e: sbox_lookup = 8'h19; 8'h8f: sbox_lookup = 8'h73;
            8'h90: sbox_lookup = 8'h60; 8'h91: sbox_lookup = 8'h81; 8'h92: sbox_lookup = 8'h4f; 8'h93: sbox_lookup = 8'hdc;
            8'h94: sbox_lookup = 8'h22; 8'h95: sbox_lookup = 8'h2a; 8'h96: sbox_lookup = 8'h90; 8'h97: sbox_lookup = 8'h88;
            8'h98: sbox_lookup = 8'h46; 8'h99: sbox_lookup = 8'hee; 8'h9a: sbox_lookup = 8'hb8; 8'h9b: sbox_lookup = 8'h14;
            8'h9c: sbox_lookup = 8'hde; 8'h9d: sbox_lookup = 8'h5e; 8'h9e: sbox_lookup = 8'h0b; 8'h9f: sbox_lookup = 8'hdb;
            8'ha0: sbox_lookup = 8'he0; 8'ha1: sbox_lookup = 8'h32; 8'ha2: sbox_lookup = 8'h3a; 8'ha3: sbox_lookup = 8'h0a;
            8'ha4: sbox_lookup = 8'h49; 8'ha5: sbox_lookup = 8'h06; 8'ha6: sbox_lookup = 8'h24; 8'ha7: sbox_lookup = 8'h5c;
            8'ha8: sbox_lookup = 8'hc2; 8'ha9: sbox_lookup = 8'hd3; 8'haa: sbox_lookup = 8'hac; 8'hab: sbox_lookup = 8'h62;
            8'hac: sbox_lookup = 8'h91; 8'had: sbox_lookup = 8'h95; 8'hae: sbox_lookup = 8'he4; 8'haf: sbox_lookup = 8'h79;
            8'hb0: sbox_lookup = 8'he7; 8'hb1: sbox_lookup = 8'hc8; 8'hb2: sbox_lookup = 8'h37; 8'hb3: sbox_lookup = 8'h6d;
            8'hb4: sbox_lookup = 8'h8d; 8'hb5: sbox_lookup = 8'hd5; 8'hb6: sbox_lookup = 8'h4e; 8'hb7: sbox_lookup = 8'ha9;
            8'hb8: sbox_lookup = 8'h6c; 8'hb9: sbox_lookup = 8'h56; 8'hba: sbox_lookup = 8'hf4; 8'hbb: sbox_lookup = 8'hea;
            8'hbc: sbox_lookup = 8'h65; 8'hbd: sbox_lookup = 8'h7a; 8'hbe: sbox_lookup = 8'hae; 8'hbf: sbox_lookup = 8'h08;
            8'hc0: sbox_lookup = 8'hba; 8'hc1: sbox_lookup = 8'h78; 8'hc2: sbox_lookup = 8'h25; 8'hc3: sbox_lookup = 8'h2e;
            8'hc4: sbox_lookup = 8'h1c; 8'hc5: sbox_lookup = 8'ha6; 8'hc6: sbox_lookup = 8'hb4; 8'hc7: sbox_lookup = 8'hc6;
            8'hc8: sbox_lookup = 8'he8; 8'hc9: sbox_lookup = 8'hdd; 8'hca: sbox_lookup = 8'h74; 8'hcb: sbox_lookup = 8'h1f;
            8'hcc: sbox_lookup = 8'h4b; 8'hcd: sbox_lookup = 8'hbd; 8'hce: sbox_lookup = 8'h8b; 8'hcf: sbox_lookup = 8'h8a;
            8'hd0: sbox_lookup = 8'h70; 8'hd1: sbox_lookup = 8'h3e; 8'hd2: sbox_lookup = 8'hb5; 8'hd3: sbox_lookup = 8'h66;
            8'hd4: sbox_lookup = 8'h48; 8'hd5: sbox_lookup = 8'h03; 8'hd6: sbox_lookup = 8'hf6; 8'hd7: sbox_lookup = 8'h0e;
            8'hd8: sbox_lookup = 8'h61; 8'hd9: sbox_lookup = 8'h35; 8'hda: sbox_lookup = 8'h57; 8'hdb: sbox_lookup = 8'hb9;
            8'hdc: sbox_lookup = 8'h86; 8'hdd: sbox_lookup = 8'hc1; 8'hde: sbox_lookup = 8'h1d; 8'hdf: sbox_lookup = 8'h9e;
            8'he0: sbox_lookup = 8'he1; 8'he1: sbox_lookup = 8'hf8; 8'he2: sbox_lookup = 8'h98; 8'he3: sbox_lookup = 8'h11;
            8'he4: sbox_lookup = 8'h69; 8'he5: sbox_lookup = 8'hd9; 8'he6: sbox_lookup = 8'h8e; 8'he7: sbox_lookup = 8'h94;
            8'he8: sbox_lookup = 8'h9b; 8'he9: sbox_lookup = 8'h1e; 8'hea: sbox_lookup = 8'h87; 8'heb: sbox_lookup = 8'he9;
            8'hec: sbox_lookup = 8'hce; 8'hed: sbox_lookup = 8'h55; 8'hee: sbox_lookup = 8'h28; 8'hef: sbox_lookup = 8'hdf;
            8'hf0: sbox_lookup = 8'h8c; 8'hf1: sbox_lookup = 8'ha1; 8'hf2: sbox_lookup = 8'h89; 8'hf3: sbox_lookup = 8'h0d;
            8'hf4: sbox_lookup = 8'hbf; 8'hf5: sbox_lookup = 8'he6; 8'hf6: sbox_lookup = 8'h42; 8'hf7: sbox_lookup = 8'h68;
            8'hf8: sbox_lookup = 8'h41; 8'hf9: sbox_lookup = 8'h99; 8'hfa: sbox_lookup = 8'h2d; 8'hfb: sbox_lookup = 8'h0f;
            8'hfc: sbox_lookup = 8'hb0; 8'hfd: sbox_lookup = 8'h54; 8'hfe: sbox_lookup = 8'hbb; 8'hff: sbox_lookup = 8'h16;
            default: sbox_lookup = 8'h00;
        endcase
    endfunction


    function automatic logic [31:0] rcon_lookup(input logic [3:0] round);
        case (round)
            4'd0:  rcon_lookup = 32'h00000000;
            4'd1:  rcon_lookup = 32'h01000000;
            4'd2:  rcon_lookup = 32'h02000000;
            4'd3:  rcon_lookup = 32'h04000000;
            4'd4:  rcon_lookup = 32'h08000000;
            4'd5:  rcon_lookup = 32'h10000000;
            4'd6:  rcon_lookup = 32'h20000000;
            4'd7:  rcon_lookup = 32'h40000000;
            4'd8:  rcon_lookup = 32'h80000000;
            4'd9:  rcon_lookup = 32'h1B000000;
            4'd10: rcon_lookup = 32'h36000000;
            default: rcon_lookup = 32'h00000000;
        endcase
    endfunction

    /*Helper Functions
        Included typedef for State, Key, Data (State/Key Matrix Row)
        SBox Lookup: Index into the SBox Array
        RCon Lookup: Index into the RCon Array
        array_to_unpack: Unpacked array (data_t) -> packed 128-bit vector
        unpack_to_array: Packed 128-bit vector -> unpacked array (data_t)
        */
    typedef logic [7:0] state_t [0:3][0:3];     // [row][col]
    typedef logic [7:0] key_t [0:3][0:3];       // [row][col]
    typedef logic [31:0] data_t [0:3][0:0];     // 4 32-bit words
    typedef logic [7:0] data_4b4_t [0:3][0:3];     // 4 by 4 8-bit words
    typedef logic [7:0] byte_t;

    function automatic key_t clear_key(input key_t key_in);
        key_t key_out;
        foreach (key_out[i,j])
            key_out[i][j] = 8'h00;
        return key_out;
    endfunction

    function automatic state_t clear_data(input state_t state_in);
        state_t state_out;
        foreach (state_out[i,j])
            state_out[i][j] = 8'h00;
        return state_out;
    endfunction
    
    //array_to_unpack: flattens four 32-bit words into one 128-bit vector
    function automatic logic [127:0] array_to_unpack(input logic [31:0] data [0:3][0:0]);
        logic [127:0] data_exp;
        data_exp[127:96] = data[0][0];
        data_exp[95:64]  = data[1][0];
        data_exp[63:32]  = data[2][0];
        data_exp[31:0]   = data[3][0];
        return data_exp;
    endfunction

    //unpack_to_array: splits a 128-bit vector into four 32-bit words
    function automatic data_t unpack_to_array(input logic [127:0] data_in);
        data_t data_out; 
        data_out[0][0] = data_in[127:96];
        data_out[1][0] = data_in[95:64];
        data_out[2][0] = data_in[63:32];
        data_out[3][0] = data_in[31:0];       
        return data_out; 
    endfunction

    function automatic data_4b4_t fourb_to_1b(input logic [31:0] data [0:10][0:3], input int row);
        data_4b4_t result;
        for (int i = 0; i < 4; i++) begin
            result[0][i] = data[row][i][31:24];
            result[1][i] = data[row][i][23:16];
            result[2][i] = data[row][i][15:8];
            result[3][i] = data[row][i][7:0];
        end
        return result;
    endfunction
    
    //AddRoundKey: XORs each state byte with the matching round-key byte.
    function automatic state_t AddRoundKey(input state_t state, input key_t key);
        state_t state_out;
        for (int i = 0; i < 4; i++) begin
            for (int j = 0; j < 4; j++) begin
                state_out[i][j] = state[i][j] ^ key[i][j];
            end
        end
        return state_out;
    endfunction

    //SubBytes: replaces every state byte with its S-Box value.
    function automatic state_t SubBytes(input state_t state);
        state_t state_out;
        for (int i = 0; i < 4; i++) begin
            for (int j = 0; j < 4; j++ ) begin
                state_out[i][j] = sbox_lookup(state[i][j]);
            end
        end
        return state_out;
    endfunction

    /* ShiftRows: rotates row r left by r bytes (row 0 unchanged,
       row 1 by 1, row 2 by 2, row 3 by 3).*/
    function automatic state_t ShiftRows(input state_t state);
        state_t state_out;

        state_out[0][0] = state[0][0];
        state_out[0][1] = state[0][1];
        state_out[0][2] = state[0][2];
        state_out[0][3] = state[0][3];

        state_out[1][0] = state[1][1];
        state_out[1][1] = state[1][2];
        state_out[1][2] = state[1][3];
        state_out[1][3] = state[1][0];

        state_out[2][0] = state[2][2];
        state_out[2][1] = state[2][3];
        state_out[2][2] = state[2][0];
        state_out[2][3] = state[2][1];

        state_out[3][0] = state[3][3];
        state_out[3][1] = state[3][0];
        state_out[3][2] = state[3][1];
        state_out[3][3] = state[3][2];

        return state_out;
    endfunction

    /*MixColumns: 
        Multiplies the fixed matrix in GF(2^8) so that [i][j]*[j][i]
            x01: Byte Remains Unchanged
            x02: Logical left shift by 1. If the Original Byte MSB was 1, the shifted 
                result must also be XORed with 8'h1B (0001 1011 based on AES Polynomial)
            x03: x02 XOR Original Byte
        Create Functions for Multiplying x02 and x03, and apply to Mix Columns
    */
    // mult2: multiply by 0x02 in GF(2^8) (xtime).
    function automatic byte_t mult2(input byte_t b);
        return {b[6:0], 1'b0} ^ (b[7] ? 8'h1B : 8'h00);
    endfunction

    // mult3: multiply by 0x03 in GF(2^8), computed as (b*2) XOR b.
    function automatic byte_t mult3(input byte_t b);
        return mult2(b) ^ b;
    endfunction
    
    // MixColumns: treats each column as a polynomial and multiplies it by
    // the fixed AES matrix [2 3 1 1; 1 2 3 1; 1 1 2 3; 3 1 1 2] in GF(2^8).
    function automatic state_t MixColumns(input state_t state);
        state_t state_out;
        for (int i = 0; i < 4; i++) begin
            state_out[0][i] = (mult2(state[0][i])) ^ (mult3(state[1][i])) ^ state[2][i] ^ state[3][i];
            state_out[1][i] = state[0][i] ^ (mult2(state[1][i])) ^ (mult3(state[2][i])) ^ state[3][i];
            state_out[2][i] = state[0][i] ^ state[1][i] ^ (mult2(state[2][i])) ^ (mult3(state[3][i]));
            state_out[3][i] = (mult3(state[0][i])) ^ state[1][i] ^ state[2][i] ^ (mult2(state[3][i]));
        end
        return state_out;
    endfunction

    // key_funct: key-schedule core transform on a 32-bit word.
    // RotWord (rotate left one byte) followed by SubWord (S-Box each byte).
    function automatic logic [31:0] key_funct(input logic [31:0] word_in);
        logic [31:0] rot_word;
        logic [31:0] sub_word;

        rot_word = {word_in[23:0], word_in[31:24]};
        sub_word[31:24] = sbox_lookup(rot_word[31:24]);
        sub_word[23:16] = sbox_lookup(rot_word[23:16]);
        sub_word[15:8]  = sbox_lookup(rot_word[15:8]);
        sub_word[7:0]   = sbox_lookup(rot_word[7:0]);

        return sub_word;
    endfunction

endpackage
