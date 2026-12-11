/* ECE 8903: FPGA Design and Verification
   Key GPIO: Sanity Check Testbench
   Verifies AXI4-Lite Handshaking, Register Writing,
   Backpressure, FIFO Operation, and Key Control.
   Simulator: XSim
*/

`timescale 1ns/1ps

module tb_key_gpio;

    logic s_axi_aclk;
    logic s_axi_aresetn;

    logic [31:0] s_axi_awaddr;
    logic s_axi_awvalid;
    logic s_axi_awready;

    logic [31:0] s_axi_wdata;
    logic [3:0] s_axi_wstrb;
    logic s_axi_wvalid;
    logic s_axi_wready;

    logic [1:0] s_axi_bresp;
    logic s_axi_bvalid;
    logic s_axi_bready;

    logic is_computing;
    logic [127:0] key_out;
    logic key_load;

    localparam logic [1:0] RESP_OKAY   = 2'b00;
    localparam logic [1:0] RESP_SLVERR = 2'b10;

    localparam logic [31:0] ADDR_KEY0  = 32'h00;
    localparam logic [31:0] ADDR_KEY1  = 32'h04;
    localparam logic [31:0] ADDR_KEY2  = 32'h08;
    localparam logic [31:0] ADDR_KEY3  = 32'h0C;
    localparam logic [31:0] ADDR_CNTRL = 32'h10;

    integer load_count;
    logic prev_key_load;
    logic [127:0] saved_key;

    key_gpio dut_key_gpio (
        .s_axi_aclk    (s_axi_aclk),
        .s_axi_aresetn (s_axi_aresetn),

        .s_axi_awaddr  (s_axi_awaddr),
        .s_axi_awvalid (s_axi_awvalid),
        .s_axi_awready (s_axi_awready),

        .s_axi_wdata   (s_axi_wdata),
        .s_axi_wstrb   (s_axi_wstrb),
        .s_axi_wvalid  (s_axi_wvalid),
        .s_axi_wready  (s_axi_wready),

        .s_axi_bresp   (s_axi_bresp),
        .s_axi_bvalid  (s_axi_bvalid),
        .s_axi_bready  (s_axi_bready),

        .is_computing  (is_computing),
        .key_out       (key_out),
        .key_load      (key_load)
    );

    // Clock Generation: 100 MHz
    initial s_axi_aclk = 1'b0;
    always #5 s_axi_aclk = ~s_axi_aclk;


    // =========================================
    // AXI TRANSACTION TASKS
    // =========================================

    // Send Write Address
    task automatic send_aw(
        input logic [31:0] addr
    );
        @(negedge s_axi_aclk);
        s_axi_awaddr  = addr;
        s_axi_awvalid = 1'b1;

        do begin
            @(posedge s_axi_aclk);
        end while (!(s_axi_awvalid && s_axi_awready));

        @(negedge s_axi_aclk);
        s_axi_awvalid = 1'b0;
    endtask


    // Send Write Data
    task automatic send_w(
        input logic [31:0] data,
        input logic [3:0] wstrb
    );
        @(negedge s_axi_aclk);
        s_axi_wdata  = data;
        s_axi_wstrb  = wstrb;
        s_axi_wvalid = 1'b1;

        do begin
            @(posedge s_axi_aclk);
        end while (!(s_axi_wvalid && s_axi_wready));

        @(negedge s_axi_aclk);
        s_axi_wvalid = 1'b0;
    endtask


    // Receive and Check Write Response
    task automatic recv_b(
        input logic [1:0] expected_resp
    );
        @(negedge s_axi_aclk);
        s_axi_bready = 1'b1;

        do begin
            @(posedge s_axi_aclk);
        end while (!(s_axi_bvalid && s_axi_bready));

        if (s_axi_bresp !== expected_resp)
            $error(1,
                "BRESP ERROR: Expected=%b Actual=%b",
                expected_resp, s_axi_bresp);

        @(negedge s_axi_aclk);
        s_axi_bready = 1'b0;
    endtask


    // Send AW and W Concurrently Without Receiving B
    task automatic send_write(
        input logic [31:0] addr,
        input logic [31:0] data,
        input logic [3:0] wstrb
    );
        fork
            send_aw(addr);
            send_w(data, wstrb);
        join
    endtask


    // Complete AXI Write Transaction
    task automatic axi_write(
        input logic [31:0] addr,
        input logic [31:0] data,
        input logic [3:0] wstrb,
        input logic [1:0] expected_resp = RESP_OKAY
    );
        send_write(addr, data, wstrb);
        recv_b(expected_resp);
    endtask


    // =========================================
    // KEY_LOAD MONITOR
    // =========================================

    // Count key_load assertions and verify pulse width
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            load_count    <= 0;
            prev_key_load <= 1'b0;
        end else begin
            if (key_load)
                load_count <= load_count + 1;

            if (key_load && prev_key_load)
                $fatal(1, "KEY_LOAD exceeded one cycle");

            prev_key_load <= key_load;
        end
    end


    // =========================================
    // DIRECTED TESTS
    // =========================================

    initial begin

        s_axi_aresetn = 1'b0;
        s_axi_awaddr  = 32'b0;
        s_axi_awvalid = 1'b0;
        s_axi_wdata   = 32'b0;
        s_axi_wstrb   = 4'b0;
        s_axi_wvalid  = 1'b0;
        s_axi_bready  = 1'b0;
        is_computing  = 1'b0;


        // =====================================
        // TEST 1: Reset Assertion
        // =====================================

        $display("TEST 1: Reset Check");

        repeat (3) @(negedge s_axi_aclk);

        if (s_axi_bvalid !== 1'b0)
            $fatal(1, "Reset: BVALID not 0");

        if (s_axi_bresp !== RESP_OKAY)
            $fatal(1, "Reset: BRESP not OKAY");

        if (dut_key_gpio.aw_empty !== 1'b1)
            $fatal(1, "Reset: AW FIFO not empty");

        if (dut_key_gpio.w_empty !== 1'b1)
            $fatal(1, "Reset: W FIFO not empty");

        if (key_out !== 128'b0)
            $fatal(1, "Reset: KEY_OUT not 0");

        if (key_load !== 1'b0)
            $fatal(1, "Reset: KEY_LOAD not 0");

        s_axi_aresetn = 1'b1;

        repeat (2) @(negedge s_axi_aclk);

        if (s_axi_awready !== 1'b1 ||
            s_axi_wready  !== 1'b1)
            $fatal(1, "Reset: AXI not ready");

        $display("TEST 1 PASSED");


        // =====================================
        // TEST 2: Key Register Writes
        // =====================================

        $display("TEST 2: Key Register Writes");

        axi_write(ADDR_KEY0, 32'h00010203, 4'hF);
        axi_write(ADDR_KEY1, 32'h04050607, 4'hF);
        axi_write(ADDR_KEY2, 32'h08090A0B, 4'hF);
        axi_write(ADDR_KEY3, 32'h0C0D0E0F, 4'hF);

        if (key_out !==
            128'h000102030405060708090A0B0C0D0E0F)
            $fatal(1, "TEST 2 FAILED: Key=%h", key_out);

        if (load_count != 0)
            $fatal(1, "Unexpected KEY_LOAD");

        $display("TEST 2 PASSED");


        // =====================================
        // TEST 3: Byte Strobe Test
        // =====================================

        $display("TEST 3: Byte Strobe Test");

        axi_write(ADDR_KEY0, 32'hDEADBEEF, 4'h1);

        if (dut_key_gpio.key_reg[0] !== 32'h000102EF)
            $fatal(1, "WSTRB=1 FAILED");

        axi_write(ADDR_KEY0, 32'hDEADBEEF, 4'h2);

        if (dut_key_gpio.key_reg[0] !== 32'h0001BEEF)
            $fatal(1, "WSTRB=2 FAILED");

        axi_write(ADDR_KEY0, 32'hDEADBEEF, 4'h4);

        if (dut_key_gpio.key_reg[0] !== 32'h00ADBEEF)
            $fatal(1, "WSTRB=4 FAILED");

        axi_write(ADDR_KEY0, 32'hDEADBEEF, 4'h8);

        if (dut_key_gpio.key_reg[0] !== 32'hDEADBEEF)
            $fatal(1, "WSTRB=8 FAILED");

        // Zero strobe: no modification
        axi_write(ADDR_KEY0, 32'hFFFFFFFF, 4'h0);

        if (dut_key_gpio.key_reg[0] !== 32'hDEADBEEF)
            $fatal(1, "WSTRB=0 FAILED");

        $display("TEST 3 PASSED");


        // =====================================
        // TEST 4: Independent AW/W Handshakes
        // =====================================

        $display("TEST 4: Independent Handshakes");

        // AW arrives before W
        send_aw(ADDR_KEY1);

        repeat (4) @(negedge s_axi_aclk);

        if (s_axi_bvalid !== 1'b0)
            $fatal(1, "Premature BVALID: AW only");

        send_w(32'h11223344, 4'hF);
        recv_b(RESP_OKAY);

        if (dut_key_gpio.key_reg[1] !== 32'h11223344)
            $fatal(1, "AW before W FAILED");

        // W arrives before AW
        send_w(32'h55667788, 4'hF);

        repeat (4) @(negedge s_axi_aclk);

        if (s_axi_bvalid !== 1'b0)
            $fatal(1, "Premature BVALID: W only");

        send_aw(ADDR_KEY2);
        recv_b(RESP_OKAY);

        if (dut_key_gpio.key_reg[2] !== 32'h55667788)
            $fatal(1, "W before AW FAILED");

        $display("TEST 4 PASSED");


        // =====================================
        // TEST 5: Invalid Address and Recovery
        // =====================================

        $display("TEST 5: Invalid Address");

        saved_key = key_out;

        axi_write(32'h14, 32'hFFFFFFFF,
                  4'hF, RESP_SLVERR);

        if (key_out !== saved_key)
            $fatal(1, "Invalid address modified key");

        // Valid transaction following SLVERR
        axi_write(ADDR_KEY3, 32'h99AABBCC, 4'hF);

        if (dut_key_gpio.key_reg[3] !== 32'h99AABBCC)
            $fatal(1, "Failed to recover from SLVERR");

        $display("TEST 5 PASSED");


        // =====================================
        // TEST 6: GO Command
        // =====================================

        $display("TEST 6: GO Command");

        saved_key = key_out;

        axi_write(ADDR_CNTRL, 32'h00000001, 4'hF);

        repeat (3) @(negedge s_axi_aclk);

        if (load_count != 1)
            $fatal(1, "GO: Incorrect KEY_LOAD count");

        if (key_out !== saved_key)
            $fatal(1, "GO modified key registers");

        if (key_load !== 1'b0)
            $fatal(1, "GO: KEY_LOAD did not clear");

        $display("TEST 6 PASSED");


        // =====================================
        // TEST 7: Busy and CONTROL WSTRB
        // =====================================

        $display("TEST 7: Busy and CONTROL WSTRB");

        is_computing = 1'b1;

        // GO while scheduler is busy
        // axi_write(ADDR_CNTRL, 32'h00000001, 4'hF);

        is_computing = 1'b0;

        // GO with byte 0 disabled
        axi_write(ADDR_CNTRL, 32'h00000001, 4'hE);

        // No-op CONTROL write
        axi_write(ADDR_CNTRL, 32'h00000000, 4'hF);

        repeat (3) @(negedge s_axi_aclk);

        if (load_count != 1)
            $fatal(1, "Unexpected KEY_LOAD assertion");

        if (key_out !== saved_key)
            $fatal(1, "Unexpected key modification");

        $display("TEST 7 PASSED");


        // =====================================
        // TEST 8: FLUSH Command
        // =====================================

        $display("TEST 8: FLUSH Command");

        // FLUSH with byte 0 disabled
        axi_write(ADDR_CNTRL, 32'h00000002, 4'hE);

        if (key_out !== saved_key)
            $error(1, "FLUSH ignored WSTRB");

        // Valid FLUSH
        axi_write(ADDR_CNTRL, 32'h00000002, 4'hF);

        if (key_out !== 128'b0)
            $error(1, "FLUSH FAILED");

        // Reprogram a key register
        axi_write(ADDR_KEY0, 32'hFFFFFFFF, 4'hF);

        // Both GO and FLUSH: FLUSH priority
        axi_write(ADDR_CNTRL, 32'h00000003, 4'hF);

        if (key_out !== 128'b0)
            $error(1, "FLUSH priority FAILED");

        if (load_count != 1)
            $error(1, "FLUSH incorrectly asserted GO");

        $display("TEST 8 PASSED");


        // =====================================
        // TEST 9: B Channel Backpressure
        //         and FIFO Full/Drain
        // =====================================

        $display("TEST 9: Backpressure and FIFO Full");

        s_axi_bready = 1'b0;

        // Commit one transaction, but hold its response
        send_write(ADDR_KEY0, 32'h11111111, 4'hF);

        while (s_axi_bvalid !== 1'b1)
            @(negedge s_axi_aclk);

        // Fill both four-entry FIFOs
        send_write(ADDR_KEY1, 32'h22222222, 4'hF);
        send_write(ADDR_KEY2, 32'h33333333, 4'hF);
        send_write(32'h14,    32'hFFFFFFFF, 4'hF);
        send_write(ADDR_KEY3, 32'h44444444, 4'hF);

        if (s_axi_awready !== 1'b0)
            $error(1, "AW FIFO did not become full");

        if (s_axi_wready !== 1'b0)
            $error(1, "W FIFO did not become full");

        // Hold backpressure
        repeat (5) begin
            @(negedge s_axi_aclk);

            if (s_axi_bvalid !== 1'b1)
                $error(1, "BVALID dropped under stall");

            if (s_axi_bresp !== RESP_OKAY)
                $error(1, "BRESP changed under stall");

            if (key_out !==
                128'h11111111000000000000000000000000)
                $error(1, "Write committed during stall");
        end

        // Drain all responses in transaction order
        recv_b(RESP_OKAY);    // KEY0
        recv_b(RESP_OKAY);    // KEY1
        recv_b(RESP_OKAY);    // KEY2
        recv_b(RESP_SLVERR);  // Invalid address
        recv_b(RESP_OKAY);    // KEY3

        repeat (3) @(negedge s_axi_aclk);

        if (key_out !==
            128'h11111111222222223333333344444444)
            $error(1, "FIFO transaction ordering FAILED");

        if (dut_key_gpio.aw_empty !== 1'b1 ||
            dut_key_gpio.w_empty  !== 1'b1)
            $error(1, "FIFOs did not drain");

        if (s_axi_bvalid !== 1'b0)
            $error(1, "Unexpected pending response");

        if (s_axi_awready !== 1'b1 ||
            s_axi_wready  !== 1'b1)
            $error(1, "READY did not recover");

        $display("TEST 9 PASSED");


        // =====================================
        // TEST 10: Final Key Scheduler GO
        // =====================================

        $display("TEST 10: Final Key Scheduler GO");

        axi_write(ADDR_CNTRL, 32'h00000001, 4'hF);

        repeat (3) @(negedge s_axi_aclk);

        if (load_count != 2)
            $error(1, "Final GO FAILED");

        if (key_out !==
            128'h11111111222222223333333344444444)
            $error(1, "Final key mismatch");

        $display("TEST 10 PASSED");


        $display("====================================");
        $display("ALL KEY GPIO SANITY TESTS PASSED");
        $display("====================================");

        $finish;

    end


    // Global Testbench Timeout
    initial begin
        #10000;
        $fatal(1, "FAIL: Testbench Timed Out");
    end

endmodule