/* ECE 8903: FPGA Design and Verification
   Key Wrapper: AXI4-Lite Key GPIO + AES-128 Key Scheduler

   PS -> Key GPIO -> Key Schedule -> AES Core
*/

module key_wrapper (
    input  logic         s_axi_aclk,
    input  logic         s_axi_aresetn,

    // AXI4-Lite Write Address Channel
    input  logic [31:0]  s_axi_awaddr,
    input  logic [2:0]   s_axi_awprot, // Unused
    input  logic         s_axi_awvalid,
    output logic         s_axi_awready,

    // AXI4-Lite Write Data Channel
    input  logic [31:0]  s_axi_wdata,
    input  logic [3:0]   s_axi_wstrb,
    input  logic         s_axi_wvalid,
    output logic         s_axi_wready,

    // AXI4-Lite Write Response Channel
    output logic [1:0]   s_axi_bresp,
    output logic         s_axi_bvalid,
    input  logic         s_axi_bready,

    // Key Scheduler Outputs
    output logic [31:0]  key_rounds [0:10][0:3],
    output logic         key_ready
);

    // Internal Connections
    logic [127:0] key_out;
    logic         key_load;
    logic         is_computing;

    // Key GPIO
    key_gpio u_key_gpio (
        .s_axi_aclk     (s_axi_aclk),
        .s_axi_aresetn  (s_axi_aresetn),

        .s_axi_awaddr   (s_axi_awaddr),
        .s_axi_awvalid  (s_axi_awvalid),
        .s_axi_awready  (s_axi_awready),

        .s_axi_wdata    (s_axi_wdata),
        .s_axi_wstrb    (s_axi_wstrb),
        .s_axi_wvalid   (s_axi_wvalid),
        .s_axi_wready   (s_axi_wready),

        .s_axi_bresp    (s_axi_bresp),
        .s_axi_bvalid   (s_axi_bvalid),
        .s_axi_bready   (s_axi_bready),

        .is_computing   (is_computing),
        .key_out        (key_out),
        .key_load       (key_load)
    );

    // Key Scheduler
    key_schedule u_key_schedule (
        .sys_clk       (s_axi_aclk),
        .sys_rst_n     (s_axi_aresetn),

        .key_load      (key_load),
        .key_in        (key_out),

        .key_rounds    (key_rounds),
        .is_computing  (is_computing),
        .key_ready     (key_ready)
    );

endmodule