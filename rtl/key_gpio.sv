/*ECE 8903: FPGA Design and Verification
Key Comm: AXI4-Lite slave (PS) -> Key Schedule

Register map (32-bit, word aligned) -> wraddr[7:2]:
    0x00 KEY0:   key[127:96]
    0x04 KEY1:   key[95:64]
    0x08 KEY2:   key[63:32]
    0x0C KEY3:   key[31:0]
    0x10 CTRL:   Communicate with PS, RW ([0] GO (rising edge), [1] FLUSH (rising edge))

Architecture:
    Independent AW and W holding FIFOs
    Four entries per FIFO
    Independent AW/W handshakes
    One outstanding B response at a time
NEED TO FINISH */

module key_comm (
    input  logic         s_axi_aclk,
    input  logic         s_axi_aresetn,

    // AXI4-Lite Write Control Signals
    input  logic [31:0]  s_axi_awaddr,
    input  logic         s_axi_awvalid,
    output logic         s_axi_awready,

    input  logic [31:0]  s_axi_wdata,
    input  logic [3:0]   s_axi_wstrb, //Will always just be 4'b1111
    input  logic         s_axi_wvalid,
    output logic         s_axi_wready,

    output logic [1:0]   s_axi_bresp,
    output logic         s_axi_bvalid,
    input  logic         s_axi_bready,

    //Key Scheduler Controller
    input  logic         is_computing,
    input  logic         key_ready, //Send to the Key Scheduler
    output logic [127:0] key_out, //Actual Key gets Sent
    output logic         key_load //Flag Sent out to the Key Scheduler
);
    //Key Registers, PS Register, PL Register
    /*  Key Registers: Store Key Words 0 - 4
        Address Control: Report all Transactions Written to
        Address Status: Reports Ready, Complete, Error
    */
    localparam logic [5:0] ADDR_KEY0        = 6'h00;
    localparam logic [5:0] ADDR_KEY1        = 6'h04;
    localparam logic [5:0] ADDR_KEY2        = 6'h08;
    localparam logic [5:0] ADDR_KEY3        = 6'h0C;
    // localparam logic [5:0] ADDR_CONTROL     = 6'h10;
    // localparam logic [5:0] ADDR_STATUS      = 6'h14;

    //BRESP & Status Reg Values
    localparam logic [1:0] RESP_OKAY   = 2'b00;
    localparam logic [1:0] RESP_SLVERR = 2'b10;
    
    logic [31:0] key_reg [0:3];
    logic [1:0] status_reg;

    //AW W B Flags
    logic aw_hold, w_hold;
    logic aw_go, w_go, b_go;
    logic aw_empty, w_empty;
    logic aw_full, w_full;
    logic aw_latch, w_latch; //If go encountered
    logic write_commit;

    logic [31:0] commit_awaddr;
    logic [31:0] commit_wdata;
    logic [3:0]  commit_wstrb;

    //AXI Handshake Assignment
    assign s_axi_awready = s_axi_aresetn && ~aw_hold; //As long as no Address is within the Holding zone, it can accept. Multiple Addresses Sent (Array, 4)
    assign s_axi_wready  = s_axi_aresetn && ~w_hold;  //As long as no Write is within the Holding zone, it can accept. Multiple Writes Sent (Array, 4) 
    // assign s_axi_bvalid  = aw_latch && w_latch; //If both are encountered, b_valid is high

    assign aw_go = s_axi_awready && s_axi_awvalid;
    assign  w_go = s_axi_wready  && s_axi_wvalid; 
    assign  b_go = s_axi_bready  && s_axi_bvalid; 

    //For BRESP, if aw_latch && w_latch is GOOD, send an OKAY, if not send an SLVERR
    assign s_axi_bresp = ((aw_latch && w_latch) || ) ? RESP_OKAY : RESP_SLVERR;    
    //FIFO-Hold Queue for aw_hold and w_hold -> Use Pointer to keep Track
    logic [31:0] aw_hold_fifo [0:3];
    logic [31:0] w_hold_fifo  [0:3];
    logic [31:0] wstrb_fifo   [0:3]; //Use for holding each of the Write Strobes (Write to all bits)
    logic [31:0] s_axi_rd_waddr;
    logic [31:0] s_axi_rd_wdata;  

    logic [2:0]   aw_wr_ptr;
    logic [2:0]   aw_rd_ptr;
    logic [2:0]    w_wr_ptr;
    logic [2:0]    w_rd_ptr;

    //Define AW/W FIFO Flags
    assign aw_empty = (aw_wr_ptr == aw_rd_ptr);
    assign w_empty  = (w_wr_ptr  == w_rd_ptr);
    assign aw_full = (aw_wr_ptr[1:0] == aw_rd_ptr[1:0]) && (aw_wr_ptr[2] != aw_rd_ptr[2]);
    assign w_full = (w_wr_ptr[1:0] == w_rd_ptr[1:0]) && (w_wr_ptr[2] != w_rd_ptr[2]);

    assign aw_hold  = aw_full;
    assign w_hold   = w_full;

    assign aw_latch = !aw_empty;
    assign w_latch  = !w_empty;
    assign write_commit = aw_latch && w_latch && ~s_axi_bvalid;

    always_ff @(posedge sys_clk) begin
        if (~sys_rst_n) begin
            status_reg <= 0;
        end else begin
            status_reg <= s_axi_bresp;
        end
    end

    /*Writes for all FIFOs*/
    always_ff @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            aw_wr_ptr <= 3'b000;
            w_wr_ptr  <= 3'b000;
        end else begin
            if (aw_go) begin
                aw_hold_fifo[aw_wr_ptr[1:0]] <= s_axi_awaddr;
                aw_wr_ptr <= aw_wr_ptr + 3'b001;
            end

            if (w_go) begin
                w_hold_fifo[w_wr_ptr[1:0]] <= s_axi_wdata;
                wstrb_fifo[w_wr_ptr[1:0]]  <= s_axi_wstrb;
                w_wr_ptr <= w_wr_ptr + 3'b001;
            end
        end
    end

    /*Write the oldest transaction to the commits*/
    always_comb begin
        commit_awaddr = 32'b0;
        commit_wdata = 32'b0;
        commit_wstrb = 4'b0;
        if (write_commit) begin
            commit_awaddr = aw_hold_fifo[aw_rd_ptr[1:0]];
            commit_wdata = w_hold_fifo[w_rd_ptr[1:0]];
            commit_wstrb = wstrb_fifo[w_rd_ptr[1:0]];
        end
    end

    /*FIFO Read and BResp Assertion*/
    always_ff @(posedge s_axi_aclk) begin
        if (~s_axi_aresetn) begin
            aw_rd_ptr   <= 3'b000;
            w_rd_ptr    <= 3'b000;
            s_axi_bvalid <= 1'b0;
            status_reg  <= RESP_OKAY;
        end else if (write_commit) begin
            aw_rd_ptr <= aw_rd_ptr + 3'b001;
            w_rd_ptr  <= w_rd_ptr  + 3'b001;
            s_axi_bvalid <= 1'b1;
            status_reg <= RESP_OKAY;
        end
    end

    
    /*Register Writing*/
    always_ff @(posedge s_axi_aclk) begin
        if (~s_axi_aresetn) begin 
            key_reg[0] <= 32'b0;
            key_reg[1] <= 32'b0;
            key_reg[2] <= 32'b0;
            key_reg[3] <= 32'b0;
            key_load   <= 1'b0;
        end else begin
            key_load <= 1'b0;
            if (write_commit) begin
                case(commit_awaddr[7:0])
                    ADDR_KEY0: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[0][8*b +: 8] <= commit_wdata[8*b +: 8];
                            end
                        end
                    end
                    ADDR_KEY1: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[1][8*b +: 8] <= commit_wdata[8*b +: 8];
                            end
                        end
                    end
                    ADDR_KEY2: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[2][8*b +: 8] <= commit_wdata[8*b +: 8];
                            end
                        end
                    end
                    ADDR_KEY3: begin
                        for (int i = 0; i < 4; i++) begin
                            if (commit_wstrb[i] == 1'b1) begin
                                key_reg[3][8*b +: 8] <= commit_wdata[8*b +: 8];
                            end
                        end
                    end
                    ADDR_CONTROL: begin
                        if (commit_wstrb[0]) begin //Not Writing Anything
                            if (commit_wdata[1]) begin //Flush
                                key_reg[0] <= 32'b0;
                                key_reg[1] <= 32'b0;
                                key_reg[2] <= 32'b0;
                                key_reg[3] <= 32'b0;
                            end else if (commit_wdata[0]) begin
                                if (!is_computing && key_ready) begin
                                    key_load <= 1'b1;
                                end
                            end
                        end
                    end

                    default: begin
                        //Leave Empty
                    end
                endcase
            end
        end
    end
    assign key_out  = {key_reg[0], key_reg[1], key_reg[2], key_reg[3]};
endmodule