/*ECE 8903: FPGA Design and Verification
Key Comm: AXI4-Lite slave (PS) -> Key Schedule

Register map (32-bit, word aligned) -> wraddr[7:2]:
    0x00 KEY0:   key[127:96]
    0x04 KEY1:   key[95:64]
    0x08 KEY2:   key[63:32]
    0x0C KEY3:   key[31:0]
    0x10 CONTROL:   Communicate with PS, RW ([0] GO (rising edge), [1] FLUSH (rising edge))
        CONTROL: Dictates when the Module is ready to toggle Key Load or deplete the Data

Architecture:
    Independent AW and W holding FIFOs
    Four entries per FIFO
    Independent AW/W handshakes
    One outstanding B response at a time
*/

module key_gpio(
    input logic s_axi_aclk,
    input logic s_axi_aresetn,

    input logic [31:0] s_axi_awaddr,
    input logic s_axi_awvalid,
    output logic s_axi_awready,
    input logic [31:0] s_axi_wdata,
    input logic [3:0] s_axi_wstrb,
    input logic s_axi_wvalid,
    output logic s_axi_wready,
    output logic [1:0] s_axi_bresp,
    output logic s_axi_bvalid,
    input logic s_axi_bready,

    input logic is_computing,
    output logic [127:0] key_out,
    output logic key_load
);
    /*  Key Registers: Store Key Words 0 - 4
            Address Control: Report all Transactions Written to
            Address Status: Reports Ready, Complete, Error
        Write Response Values:
            RESP_OKAY = 2'b00
            RESP_SLVERR = 2'b10
    */
    localparam logic [5:0] ADDR_KEY0 = 6'h00;
    localparam logic [5:0] ADDR_KEY1 = 6'h04;
    localparam logic [5:0] ADDR_KEY2 = 6'h08;
    localparam logic [5:0] ADDR_KEY3 = 6'h0C;
    localparam logic [5:0] ADDR_CNTRL = 6'h10;

    localparam logic [1:0] RESP_OKAY = 2'b00;
    localparam logic [1:0] RESP_SLVERR = 2'b10;

    /*AXI4-Lite Write Architecture:

    AW FIFO: Stores incoming write addresses.
        AWREADY = !aw_full
    W FIFO: Stores incoming WDATA and WSTRB.
        WREADY = !w_full
    Write Commit: When AW and W FIFOs are nonempty and the BRESP FIFO is not full.
        Pop oldest AW and W entries.
        Decode address and validate transaction.
        If successful, update register.
        Push corresponding response into BRESP FIFO.
    BRESP:
        OKAY   = Successful write.
        SLVERR = Invalid address or rejected operation.
        BVALID = !b_empty
        b_go   = BVALID && BREADY
        Pop response on b_go.
        Maintain BRESP while BVALID && !BREADY.


    ADDR_CONTROL:
        Bit 0: GO    - Assert key_load if not busy.
        Bit 1: FLUSH - Clear key registers.
        FLUSH takes priority over GO.
    */
    logic aw_full, w_full;
    logic aw_empty, w_empty;
    logic aw_go, w_go, b_go;
    logic write_commit;
    logic [1:0] bresp_commit;

    logic [31:0] commit_awaddr, commit_wdata;
    logic [3:0]  commit_wstrb;

    logic [31:0] aw_fifo [0:3];
    logic [31:0] w_fifo  [0:3];
    logic [3:0] wstrb_fifo [0:3]; 

    logic [2:0] aw_wr_ptr;
    logic [2:0] aw_rd_ptr;
    logic [2:0] w_wr_ptr;
    logic [2:0] w_rd_ptr;

    logic [31:0] key_reg [0:3];


    assign s_axi_awready = !aw_full;
    assign s_axi_wready = !w_full;

    assign aw_go = s_axi_awvalid && s_axi_awready;
    assign w_go = s_axi_wvalid && s_axi_wready;
    assign b_go = s_axi_bvalid && s_axi_bready;
    assign write_commit = !aw_empty && !w_empty && !s_axi_bvalid; //Complete with no B Response

    assign aw_empty = (aw_wr_ptr == aw_rd_ptr);
    assign w_empty = (w_wr_ptr == w_rd_ptr);
    assign aw_full = (aw_wr_ptr[1:0] == aw_rd_ptr[1:0]) && (aw_wr_ptr[2] != aw_rd_ptr[2]);
    assign w_full = (w_wr_ptr[1:0] == w_rd_ptr[1:0]) && (w_wr_ptr[2] != w_rd_ptr[2]);

    /*FIFO Writing*/
    always_ff @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            aw_wr_ptr <= 3'b0;
            w_wr_ptr <= 3'b0;
        end else begin
            if (aw_go) begin
                aw_fifo[aw_wr_ptr[1:0]] <= s_axi_awaddr;
                aw_wr_ptr <= aw_wr_ptr + 3'b001;
            end

            if (w_go) begin
                w_fifo[w_wr_ptr[1:0]] <= s_axi_wdata;
                wstrb_fifo[w_wr_ptr[1:0]]  <= s_axi_wstrb;
                w_wr_ptr <= w_wr_ptr + 3'b001;
            end
        end
    end

    /*BResp Handling*/
    always_comb begin
        case(commit_awaddr[5:0])
            ADDR_KEY0,
            ADDR_KEY1,
            ADDR_KEY2,
            ADDR_KEY3: bresp_commit = RESP_OKAY;
            ADDR_CNTRL: begin
                if (commit_wstrb[0] && commit_wdata[0] && !commit_wdata[1] && is_computing) begin
                    bresp_commit = RESP_SLVERR;
                end else begin
                    bresp_commit = RESP_OKAY;
                end
            end
            default: bresp_commit = RESP_SLVERR;
        endcase
    end

    always_ff @(posedge s_axi_aclk) begin
        if (~s_axi_aresetn) begin
            s_axi_bvalid <= 1'b0;
            s_axi_bresp <= RESP_OKAY;
        end else if (write_commit) begin
            s_axi_bvalid <= 1'b1;
            s_axi_bresp <= bresp_commit;
        end else if (b_go) begin
            s_axi_bvalid <= 1'b0;
        end
    end
    

    /*FIFO Reading*/
    always_ff @(posedge s_axi_aclk) begin
        if (~s_axi_aresetn) begin
            aw_rd_ptr <= 3'b000;
            w_rd_ptr  <= 3'b000;
        end else if (write_commit) begin
            aw_rd_ptr <= aw_rd_ptr + 3'b001;
            w_rd_ptr <= w_rd_ptr + 3'b001;
        end
    end

    assign commit_awaddr = aw_fifo[aw_rd_ptr[1:0]];
    assign commit_wdata  = w_fifo[w_rd_ptr[1:0]];
    assign commit_wstrb  = wstrb_fifo[w_rd_ptr[1:0]];

    /*Address Register Map Decoding*/
    always_ff @(posedge s_axi_aclk) begin
        if (~s_axi_aresetn) begin
            key_reg[0] <= 32'b0;
            key_reg[1] <= 32'b0;
            key_reg[2] <= 32'b0;
            key_reg[3] <= 32'b0;
            key_load <= 1'b0;
        end else begin 
            key_load <= 1'b0;
            if (write_commit && (bresp_commit == RESP_OKAY)) begin
                case(commit_awaddr[5:0])
                    ADDR_KEY0: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[0][8*i +: 8] <= commit_wdata[8*i +: 8];
                            end
                        end
                    end

                    ADDR_KEY1: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[1][8*i +: 8] <= commit_wdata[8*i +: 8];
                            end
                        end
                    end

                    ADDR_KEY2: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[2][8*i +: 8] <= commit_wdata[8*i +: 8];
                            end
                        end
                    end

                    ADDR_KEY3: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[3][8*i +: 8] <= commit_wdata[8*i +: 8];
                            end
                        end
                    end

                    ADDR_CNTRL: begin
                        if (commit_wstrb[0]) begin
                            if (commit_wdata[1]) begin //FLUSH
                                key_reg[0] <= 32'b0;
                                key_reg[1] <= 32'b0;
                                key_reg[2] <= 32'b0;
                                key_reg[3] <= 32'b0;
                            end else if (commit_wdata[0]) begin //GO
                                if (!is_computing) begin
                                    key_load <= 1'b1;
                                end else begin
                                    key_load <= 1'b0;
                                end
                            end
                        end
                    end

                    default: begin
                    end
                endcase
            end
        end
    end
    assign key_out = {key_reg[0], key_reg[1], key_reg[2], key_reg[3]};


endmodule