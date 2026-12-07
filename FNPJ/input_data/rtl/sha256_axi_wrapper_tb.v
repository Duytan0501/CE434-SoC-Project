`timescale 1ns/1ps

module sha256_axi_wrapper_tb;
    reg         clk;
    reg         reset;
    reg  [31:0] s_axi_awaddr;
    reg         s_axi_awvalid;
    wire        s_axi_awready;
    reg  [31:0] s_axi_wdata;
    reg  [ 3:0] s_axi_wstrb;
    reg         s_axi_wvalid;
    wire        s_axi_wready;
    wire [ 1:0] s_axi_bresp;
    wire        s_axi_bvalid;
    reg         s_axi_bready;
    reg  [31:0] s_axi_araddr;
    reg         s_axi_arvalid;
    wire        s_axi_arready;
    wire [31:0] s_axi_rdata;
    wire [ 1:0] s_axi_rresp;
    wire        s_axi_rvalid;
    reg         s_axi_rready;
    reg [255:0] hash_reconstructed;
    reg [31:0]  read_val;
    integer     j, i;
    integer     pass_cnt, fail_cnt;
    reg [447:0] nist_str;
    time        start_hash, end_hash;
    integer     cycle_count;
    localparam [255:0] EXP_TOI_YEU_UIT    = 256'h920c567af0b7856f601b3b9b5e31fd8dfbf4c8658514d672818b5e10dc7ea28b;
    localparam [255:0] EXP_TANPRODZ       = 256'h1c241145f61fecc7e5fb3d2811558e68b589548a671f5ad6d8b19b497539648b;
    localparam [255:0] EXP_THACOMOBIHOME  = 256'haf7b22556046c054aeaf26c243188cbe9723544cf03ccc7a79916cb9c56b01d3;
    localparam [255:0] EXP_1000A          = 256'h41edece42d63e8d9bf515a9ba6932e1c20cbc9f5a5d134645adb5db1b9737ea3;
    localparam [255:0] EXP_EMPTY          = 256'he3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855;
    localparam [255:0] EXP_NIST_56        = 256'h248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1;
    sha256_axi_wrapper dut (
        .clk           (clk),
        .rst           (reset),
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
        .s_axi_araddr  (s_axi_araddr),
        .s_axi_arvalid (s_axi_arvalid),
        .s_axi_arready (s_axi_arready),
        .s_axi_rdata   (s_axi_rdata),
        .s_axi_rresp   (s_axi_rresp),
        .s_axi_rvalid  (s_axi_rvalid),
        .s_axi_rready  (s_axi_rready)
    );
    always #10 clk = ~clk;
    task reset_dut;
        begin
            @(negedge clk);
            reset = 1'b1;
            repeat (2) @(posedge clk);
            @(negedge clk);
            reset = 1'b0;
            @(posedge clk);
        end
    endtask
    task axi_write(
        input [31:0] addr,
        input [31:0] data,
        input [ 3:0] strb
    );
        reg aw_done;
        reg w_done;
        begin
            aw_done = 1'b0;
            w_done  = 1'b0;

            @(negedge clk);
            s_axi_awaddr  = addr;
            s_axi_awvalid = 1'b1;
            s_axi_wdata   = data;
            s_axi_wstrb   = strb;
            s_axi_wvalid  = 1'b1;
            s_axi_bready  = 1'b1;

            // Chờ bắt tay cả kênh AW và W
            while (!aw_done || !w_done) begin
                @(posedge clk);
                if (s_axi_awvalid && s_axi_awready) aw_done = 1'b1;
                if (s_axi_wvalid  && s_axi_wready)  w_done  = 1'b1;
                @(negedge clk);
                if (aw_done) s_axi_awvalid = 1'b0;
                if (w_done)  s_axi_wvalid  = 1'b0;
            end
            @(posedge clk);
            while (!s_axi_bvalid) @(posedge clk);

            @(negedge clk);
            s_axi_bready = 1'b0;
        end
    endtask
    task axi_read(
        input  [31:0] addr,
        output [31:0] data
    );
        begin
            @(negedge clk);
            s_axi_araddr  = addr;
            s_axi_arvalid = 1'b1;
            s_axi_rready  = 1'b1;

            // Chờ bắt tay kênh AR
            @(posedge clk);
            while (!s_axi_arready) @(posedge clk);

            @(negedge clk);
            s_axi_arvalid = 1'b0;

            // Chờ bắt tay kênh R
            @(posedge clk);
            while (!s_axi_rvalid) @(posedge clk);
            data = s_axi_rdata;

            @(negedge clk);
            s_axi_rready = 1'b0;
        end
    endtask
    task wait_ready_for_input;
        begin
            read_val = 32'd0;
            while ((read_val & 32'h01) == 0) begin
                axi_read(32'h00, read_val);
            end
        end
    endtask
    task wait_and_read_hash(
        input [255:0] expected_hash,
        input [127:0] test_name
    );
        begin
            read_val = 32'd0;
            while ((read_val & 32'h02) == 0) begin
                axi_read(32'h00, read_val);
            end
            end_hash = $time;

            for (j = 0; j < 8; j = j + 1) begin
                axi_read(32'h20 + (j * 4), read_val);
                hash_reconstructed[255 - j*32 -: 32] = read_val;
            end

            $display("Expected : %h", expected_hash);
            $display("Got      : %h", hash_reconstructed);
            if (hash_reconstructed == expected_hash) begin
                $display("[PASS] %0s", test_name);
                pass_cnt = pass_cnt + 1;
            end else begin
                $display("[FAIL] %0s", test_name);
                fail_cnt = fail_cnt + 1;
            end
            cycle_count = (end_hash - start_hash) / 20;
            $display("Time elapsed: %0dns (%0d clock cycles)", (end_hash - start_hash), cycle_count);
        end
    endtask
    initial begin
        $dumpfile("sha256_axi_wave.vcd");
        $dumpvars(0, sha256_axi_wrapper_tb);
        clk           = 1'b0;
        reset         = 1'b1;
        s_axi_awaddr  = 32'd0;
        s_axi_awvalid = 1'b0;
        s_axi_wdata   = 32'd0;
        s_axi_wstrb   = 4'd0;
        s_axi_wvalid  = 1'b0;
        s_axi_bready  = 1'b0;
        s_axi_araddr  = 32'd0;
        s_axi_arvalid = 1'b0;
        s_axi_rready  = 1'b0;
        hash_reconstructed = 256'h0;
        pass_cnt      = 0;
        fail_cnt      = 0;

        reset_dut();

        // -------------------------------------------------------
        // TEST 1: "toi_yeu_uit" (11 bytes)
        // -------------------------------------------------------
        $display("\nTEST 1: Hashing 'toi_yeu_uit'");
        axi_write(32'h00, 32'h0000_0001, 4'b1111); // START
        wait_ready_for_input();
        start_hash = $time;

        axi_write(32'h04, "toi_", 4'b1111);
        axi_write(32'h04, "yeu_", 4'b1111);
        axi_write(32'h04, {"uit", 8'h00}, 4'b1110);
        axi_write(32'h00, 32'h0000_0002, 4'b1111); // DONE

        wait_and_read_hash(EXP_TOI_YEU_UIT, "toi_yeu_uit");
        reset_dut();

        // -------------------------------------------------------
        // TEST 2: "tanprodz" (8 bytes)
        // -------------------------------------------------------
        $display("\nTEST 2: Hashing 'tanprodz'");
        axi_write(32'h00, 32'h0000_0001, 4'b1111);
        wait_ready_for_input();
        start_hash = $time;

        axi_write(32'h04, "tanp", 4'b1111);
        axi_write(32'h04, "rodz", 4'b1111);
        axi_write(32'h00, 32'h0000_0002, 4'b1111);

        wait_and_read_hash(EXP_TANPRODZ, "tanprodz");
        reset_dut();

        // -------------------------------------------------------
        // TEST 3: "thacomobihome" (13 bytes)
        // -------------------------------------------------------
        $display("\nTEST 3: Hashing 'thacomobihome'");
        axi_write(32'h00, 32'h0000_0001, 4'b1111);
        wait_ready_for_input();
        start_hash = $time;

        axi_write(32'h04, "thac", 4'b1111);
        axi_write(32'h04, "omob", 4'b1111);
        axi_write(32'h04, "ihom", 4'b1111);
        axi_write(32'h04, {"e", 24'h000000}, 4'b1000);
        axi_write(32'h00, 32'h0000_0002, 4'b1111);

        wait_and_read_hash(EXP_THACOMOBIHOME, "thacomobihome");
        reset_dut();

        // -------------------------------------------------------
        // TEST 4: Hash 1000 ky tu 'a'
        // -------------------------------------------------------
        $display("\nTEST 4: Hashing 1000 ky tu 'a'");
        axi_write(32'h00, 32'h0000_0001, 4'b1111);
        wait_ready_for_input();
        start_hash = $time;

        for (i = 0; i < 250; i = i + 1) begin
            axi_write(32'h04, "aaaa", 4'b1111);
            wait_ready_for_input();
        end
        axi_write(32'h00, 32'h0000_0002, 4'b1111);

        wait_and_read_hash(EXP_1000A, "1000_a");
        reset_dut();

        // -------------------------------------------------------
        // TEST 5: Empty String
        // -------------------------------------------------------
        $display("\nTEST 5: Empty String");
        axi_write(32'h00, 32'h0000_0001, 4'b1111);
        wait_ready_for_input();
        start_hash = $time;

        axi_write(32'h00, 32'h0000_0002, 4'b1111);

        wait_and_read_hash(EXP_EMPTY, "Empty String");
        reset_dut();

        // -------------------------------------------------------
        // TEST 6: NIST SHA256 Example (Long Message - 56 bytes)
        // -------------------------------------------------------
        $display("\nTEST 6: NIST long message example");
        nist_str = "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq";
        axi_write(32'h00, 32'h0000_0001, 4'b1111);
        wait_ready_for_input();
        start_hash = $time;

        for (i = 0; i < 14; i = i + 1) begin
            axi_write(32'h04, nist_str >> ((13 - i) * 32), 4'b1111);
            wait_ready_for_input();
        end
        axi_write(32'h00, 32'h0000_0002, 4'b1111);

        wait_and_read_hash(EXP_NIST_56, "NIST long message");

        $display("\n=======================================================");
        $display("ALL TESTS COMPLETED: %0d PASSED, %0d FAILED", pass_cnt, fail_cnt);
        $display("=======================================================\n");
        #100;
        $stop;
    end
endmodule