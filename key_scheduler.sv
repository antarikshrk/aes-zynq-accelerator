/*ECE 8903: FPGA Design and Verification
Key Schedule: Iterative AES-128 Round Key Generation (11 round keys)
Architecture:
    1. FSM waits for key_load, latches the cipher key as round key 0.
    2. In KEY_COMPUTE, one round key is generated per clock cycle
       (cycle 1 -> round 1, cycle 2 -> round 2, ... cycle 10 -> round 10).
    3. After round 10 the FSM moves to KEY_LOAD, asserting key_ready for one
       cycle so the AES Core knows key_rounds is valid.
    is_computing is high for the full compute window (10 cycles).
*/
import aes_pkg::*; 

module key_schedule(
   input  logic        sys_clk,
   input  logic        sys_rst_n,
   input  logic        key_load,                  // Load key from GPIO registers
   input  logic [127:0] key_in,
   output logic [31:0] key_rounds [0:10][0:3],    // [round][word]
   output logic        is_computing,              // To AXI Wrapper
   output logic        key_ready                  // Key Ready flag to AES RTL
);

    /* ---------------- FSM ---------------- */
    typedef enum logic [1:0] {
        KEY_WAIT    = 2'b00,
        KEY_COMPUTE = 2'b01,
        KEY_LOAD    = 2'b10    // Done state: key_ready pulses here
    } key_state;
    key_state current_state, next_state;

    // Round counter: holds the round being computed this cycle (1..10)
    logic [3:0] round_cnt;

    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) current_state <= KEY_WAIT;
        else            current_state <= next_state;
    end

    always_comb begin
        case (current_state)
            KEY_WAIT:    next_state = key_load ? KEY_COMPUTE : KEY_WAIT;
            KEY_COMPUTE: next_state = (round_cnt == 4'd10) ? KEY_LOAD : KEY_COMPUTE;
            KEY_LOAD:    next_state = KEY_WAIT;
            default:     next_state = KEY_WAIT;
        endcase
    end

    /* ---------------- Round Counter ----------------
       Parked at 1 outside of COMPUTE, so the first compute cycle
       generates round 1. */
    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n || current_state != KEY_COMPUTE)
            round_cnt <= 4'd1;
        else
            round_cnt <= round_cnt + 4'd1;
    end

    /* ---------------- Datapath ----------------
       Round 0 is latched on key_load; rounds 1..10 are computed one per cycle
       from the previous round's registered key. */
    logic [31:0] w0, w1, w2, w3;

    always_comb begin
        w0 = key_rounds[round_cnt-1][0] ^ key_funct(key_rounds[round_cnt-1][3]) ^ {rcon_lookup(round_cnt-1), 24'h000000};
        w1 = key_rounds[round_cnt-1][1] ^ w0;
        w2 = key_rounds[round_cnt-1][2] ^ w1;
        w3 = key_rounds[round_cnt-1][3] ^ w2;
    end

    always_ff @(posedge sys_clk) begin
        if (current_state == KEY_WAIT && key_load) begin
            // Round 0: original cipher key
            key_rounds[0][0] <= key_in[127:96];
            key_rounds[0][1] <= key_in[95:64];
            key_rounds[0][2] <= key_in[63:32];
            key_rounds[0][3] <= key_in[31:0];
        end else if (current_state == KEY_COMPUTE) begin
            key_rounds[round_cnt][0] <= w0;
            key_rounds[round_cnt][1] <= w1;
            key_rounds[round_cnt][2] <= w2;
            key_rounds[round_cnt][3] <= w3;
        end
    end

    /* ---------------- Flags ---------------- */
    assign is_computing = (current_state == KEY_COMPUTE);
    assign key_ready    = (current_state == KEY_LOAD);

endmodule