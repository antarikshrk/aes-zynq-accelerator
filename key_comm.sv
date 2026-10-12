/*ECE 8903: FPGA Design and Verification
Key Comm: Use AX4-Lite to get Data from the GPIO to Key Scheduler.
        Contain 5 registers (4 Key, 1 Load)
NEED TO FINISH */
module key_comm (
    input  logic        s_axi_aclk,
    input  logic        s_axi_aresetn,

    // AXI4-Lite Write Channels (Simplified)
    input  logic [31:0] s_axi_awaddr,
    input  logic        s_axi_awvalid,
    output logic        s_axi_awready,
    input  logic [31:0] s_axi_wdata,
    input  logic        s_axi_wvalid,
    output logic        s_axi_wready,
    output logic [1:0]  s_axi_bresp,
    output logic        s_axi_bvalid,
    input  logic        s_axi_bready,

    // Outputs to your Key Scheduler
    output logic [127:0] key_out,
    output logic         key_load
);

    // Internal registers
    logic [31:0] slv_reg0, slv_reg1, slv_reg2, slv_reg3; 
    logic        aw_en;

    // Output assignment
    assign key_out = {slv_reg3, slv_reg2, slv_reg1, slv_reg0};

    // 1. Simple Handshake Logic
    assign s_axi_awready = (~s_axi_awready && s_axi_awvalid && s_axi_wvalid && aw_en);
    assign s_axi_wready  = (~s_axi_wready && s_axi_wvalid && s_axi_awvalid && aw_en);
    assign s_axi_bresp   = 2'b00; // OKAY response

    // 2. Register Write & Pulse Generation
    always_ff @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            slv_reg0 <= 0; slv_reg1 <= 0; slv_reg2 <= 0; slv_reg3 <= 0;
            key_load <= 0;
            s_axi_bvalid <= 0;
            aw_en <= 1;
        end else begin
            // Default: clear the pulse so it only lasts one cycle
            key_load <= 0; 
            
            // Handle Write Response
            if (s_axi_awready && s_axi_awvalid && s_axi_wready && s_axi_wvalid) begin
                s_axi_bvalid <= 1;
                aw_en <= 0;
                
                // Decode the address to the correct register
                case (s_axi_awaddr[5:2])
                    4'h0: slv_reg0 <= s_axi_wdata; // Offset 0x00
                    4'h1: slv_reg1 <= s_axi_wdata; // Offset 0x04
                    4'h2: slv_reg2 <= s_axi_wdata; // Offset 0x08
                    4'h3: slv_reg3 <= s_axi_wdata; // Offset 0x0C
                    4'h4: begin 
                        if (s_axi_wdata[0]) key_load <= 1; // Offset 0x10 triggers pulse
                    end
                endcase
            end else if (s_axi_bvalid && s_axi_bready) begin
                s_axi_bvalid <= 0;
                aw_en <= 1;
            end
        end
    end
endmodule