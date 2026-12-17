/* ECE 8903: FPGA Design and Verification
   AES System Top - Full Integration

   Key Wrapper -> AES Core
   DMA MM2S -> Input FIFO -> AES Core -> Output FIFO -> DMA S2MM
*/

module aes_data_top (
    input wire clk,
    input wire rst_n,

    // Key Scheduler Interface
    input wire [1407:0] key_rounds_flat,
    input wire          key_ready,

    // DMA MM2S -> AES (AXI-Stream Slave)
    input  wire [127:0] dma_input_tdata,
    input  wire         dma_input_tvalid,
    output wire         dma_input_tready,
    input  wire         dma_input_tlast,

    // AES -> DMA S2MM (AXI-Stream Master)
    output wire [127:0] dma_output_tdata,
    output wire         dma_output_tvalid,
    input  wire         dma_output_tready,
    output wire         dma_output_tlast
);

    // =========================================
    // INTERNAL SIGNALS
    // =========================================

    // Input FIFO -> AES Core
    wire [127:0] fifo_input_data;
    wire fifo_input_valid;
    wire fifo_input_ready;
    wire fifo_input_tlast;

    // AES Core -> Output FIFO
    wire [127:0] aes_output_data;
    wire aes_output_valid;
    wire aes_output_ready;
    wire aes_output_tlast;

    // Key Scheduler -> AES Core
    wire [31:0] key_rounds [0:10][0:3];
    logic key_valid;

    // =========================================
    // KEY SCHEDULER INTERFACE
    // =========================================

    // Unpack the 1408-bit round-key bus
    genvar r, c;

    generate
        for (r = 0; r < 11; r = r + 1) begin : ROUND_GEN
            for (c = 0; c < 4; c = c + 1) begin : WORD_GEN
                assign key_rounds[r][c] =
                    key_rounds_flat[1407 - 32*(4*r+c) -: 32];
            end
        end
    endgenerate

    // Key scheduler generates a single-cycle pulse.
    // Hold key_valid high once the keys are available.
    always_ff @(posedge clk) begin
        if (!rst_n)
            key_valid <= 1'b0;
        else if (key_ready)
            key_valid <= 1'b1;
    end

    // =========================================
    // INPUT FIFO
    // DMA MM2S -> AES Core
    // =========================================

    sync_fifo_wrapper input_fifo_inst (
        .S_AXIS_0_tdata   (dma_input_tdata),
        .S_AXIS_0_tvalid  (dma_input_tvalid),
        .S_AXIS_0_tready  (dma_input_tready),
        .S_AXIS_0_tlast   (dma_input_tlast),

        .M_AXIS_0_tdata   (fifo_input_data),
        .M_AXIS_0_tvalid  (fifo_input_valid),
        .M_AXIS_0_tready  (fifo_input_ready),
        .M_AXIS_0_tlast   (fifo_input_tlast),

        .s_axis_aclk_0    (clk),
        .s_axis_aresetn_0 (rst_n)
    );

    // =========================================
    // AES CORE
    // =========================================

    aes_core u_aes_core (
        .sys_clk   (clk),
        .sys_rst_n (rst_n),

        // Programmable round keys
        .key_ready  (key_valid),
        .key_rounds (key_rounds),

        // Input FIFO interface
        .sync_in_fifo_tlast (fifo_input_tlast),
        .sync_in_fifo_valid (fifo_input_valid),
        .sync_in_fifo_ready (fifo_input_ready),
        .aes_data_in        (fifo_input_data),

        // Output FIFO interface
        .sync_out_fifo_tlast (aes_output_tlast),
        .sync_out_fifo_valid (aes_output_valid),
        .sync_out_fifo_ready (aes_output_ready),
        .aes_data_out        (aes_output_data)
    );

    // =========================================
    // OUTPUT FIFO
    // AES Core -> DMA S2MM
    // =========================================

    sync_fifo_wrapper output_fifo_inst (
        .S_AXIS_0_tdata   (aes_output_data),
        .S_AXIS_0_tvalid  (aes_output_valid),
        .S_AXIS_0_tready  (aes_output_ready),
        .S_AXIS_0_tlast   (aes_output_tlast),

        .M_AXIS_0_tdata   (dma_output_tdata),
        .M_AXIS_0_tvalid  (dma_output_tvalid),
        .M_AXIS_0_tready  (dma_output_tready),
        .M_AXIS_0_tlast   (dma_output_tlast),

        .s_axis_aclk_0    (clk),
        .s_axis_aresetn_0 (rst_n)
    );

endmodule