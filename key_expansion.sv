/*ECE 8903: FPGA Design and Verification
Key Schedule: Perform Round Key Generation. Use to generate 11 Keys*/

module key_schedule(
   //input logic [31:0] key_in [3][0],
   input logic [127:0] key_in,
   output logic [31:0] key_rounds [3][10]
);
   logic [7:0] box_vals [16][16];
   key_schedule rounds (
       .s_box(box_vals)
   );

   typedef logic [31:0] data_t [3][0];
   typedef logic [127:0] data_len_t;
   function automatic data_t data_exp(input data_t data);
        data_len_t data_full;
        assign data_full[127:96] = data_out[0][0];
        assign data_full[95:64] = data_out[1][0];
        assign data_full[63:32] = data_out[2][0];
        assign data_full[31:0] = data_out[3][0];
        return data_full;
   endfunction

   function automatic data_t data_reg(input data_len_t data);
        data_t data_out;
        assign data_out[0][0] = data[127:96];
        assign data_out[1][0] = data[95:64];
        assign data_out[2][0] = data[63:32];
        assign data_out[3][0] = data[31:0];
        return data_out;
   endfunction
   
   function automatic data_t key_funct(input data_t data); //RCon done separately
       data_t data_out;
       data_len_t data_out_exp;
       logic [127:0] data_full;
       data_full = data_exp(data_out);
       data_full = {data_full[23:0], data_full[31:24]}; //Rotate Word
       data_out_exp = data_reg(data_full);
       for (int i = 0; i < 3 i++) begin
           data_out_exp[i][0] = box_vals[data_out_exp[7:4]][data_out_exp[3:1]];
       end
       return data_out_exp;
   endfunction

   assign key_rounds[3][0] = data_exp(key_in);

   /*Rounds Calculation -> FIX*/
   for (int j = 0; j <= 10; j++) begin
       for (int i = 0; i <= 3; i++) begin
           if (i == 1) begin
               key_rounds[i][j] = key_rounds[i][j-1] ^ (key_funct(key_rounds[3][j-1]) ^ (0x01000000 << (j-1)));
           end else begin
               key_rounds[i][j] = key_rounds[i][j-1] ^ key_rounds[i-1][j];
           end
       end

   end
    //Add Assertion for Verification

endmodule
