// =============================================================================
// sram.v – AXI4-Lite controller for a 4 KiB single-port SRAM hard macro
// =============================================================================

`timescale 1ns / 1ps

module sram (
    input         clk,
    input         reset,

    // AXI-Lite Slave – Write Address Channel
    input  [31:0] s_axi_awaddr,
    input         s_axi_awvalid,
    output        s_axi_awready,

    // AXI-Lite Slave – Write Data Channel
    input  [31:0] s_axi_wdata,
    input  [ 3:0] s_axi_wstrb,
    input         s_axi_wvalid,
    output        s_axi_wready,

    // AXI-Lite Slave – Write Response Channel
    output reg [ 1:0] s_axi_bresp,
    output reg        s_axi_bvalid,
    input         s_axi_bready,

    // AXI-Lite Slave – Read Address Channel
    input  [31:0] s_axi_araddr,
    input         s_axi_arvalid,
    output        s_axi_arready,

    // AXI-Lite Slave – Read Data Channel
    output reg [31:0] s_axi_rdata,
    output reg [ 1:0] s_axi_rresp,
    output reg        s_axi_rvalid,
    input         s_axi_rready
);

    localparam [19:0] SRAM_PAGE = 20'h00010; // 0x00010000–0x00010FFF
    localparam [1:0] AXI_OKAY = 2'b00, AXI_SLVERR = 2'b10;
    localparam [1:0] IDLE = 2'd0, READ_DATA = 2'd1, RMW_WRITE = 2'd2;

    reg [1:0] state;
    reg        aw_pending, w_pending;
    reg        write_in_range;
    reg [ 9:0] write_addr;
    reg [31:0] write_data;
    reg [ 3:0] write_strb;

    wire write_request = (state == IDLE) && aw_pending && w_pending;
    wire read_in_range = (s_axi_araddr[31:12] == SRAM_PAGE);

    // Buffer AW and W independently. A complete write has priority over AR;
    // an incomplete write does not block reads.
    assign s_axi_awready = !reset && !aw_pending && !s_axi_bvalid;
    assign s_axi_wready  = !reset && !w_pending && !s_axi_bvalid;
    assign s_axi_arready = !reset && (state == IDLE) &&
                           !write_request && !s_axi_rvalid;

    wire read_request = s_axi_arvalid && s_axi_arready;
    wire write_access = write_request && write_in_range && (|write_strb);
    wire full_write   = write_access && (&write_strb);
    wire rmw_write    = (state == RMW_WRITE);
    wire [31:0] macro_q;
    wire [31:0] macro_d;

    // A partial write reads the old word first. On the next edge the macro
    // stores the merged word. WSTRB selects byte lanes within the word.
    genvar lane;
    generate
        for (lane = 0; lane < 4; lane = lane + 1) begin : gen_write_byte
            assign macro_d[lane*8 +: 8] = write_strb[lane] ?
                                          write_data[lane*8 +: 8] :
                                          macro_q[lane*8 +: 8];
        end
    endgenerate

    sram_2k_macro u_macro (
        .CLK (clk),
        .CEN (reset || !(write_access || rmw_write ||
                         (read_request && read_in_range))),
        .WEN (!(full_write || rmw_write)),
        .A   (read_request ? s_axi_araddr[11:2] : write_addr),
        .D   (macro_d),
        .Q   (macro_q)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state         <= IDLE;
            aw_pending    <= 1'b0;
            w_pending     <= 1'b0;
            write_in_range <= 1'b0;
            write_addr    <= 10'b0;
            write_data    <= 32'b0;
            write_strb    <= 4'b0;
            s_axi_bvalid  <= 1'b0;
            s_axi_bresp   <= AXI_OKAY;
            s_axi_rvalid  <= 1'b0;
            s_axi_rdata   <= 32'b0;
            s_axi_rresp   <= AXI_OKAY;
        end else begin
            if (s_axi_awvalid && s_axi_awready) begin
                write_in_range <= (s_axi_awaddr[31:12] == SRAM_PAGE);
                write_addr     <= s_axi_awaddr[11:2];
                aw_pending     <= 1'b1;
            end
            if (s_axi_wvalid && s_axi_wready) begin
                write_data <= s_axi_wdata;
                write_strb <= s_axi_wstrb;
                w_pending  <= 1'b1;
            end

            if (s_axi_bvalid && s_axi_bready)
                s_axi_bvalid <= 1'b0;
            if (s_axi_rvalid && s_axi_rready)
                s_axi_rvalid <= 1'b0;

            case (state)
                IDLE: begin
                    if (write_request) begin
                        if (write_access && !full_write) begin
                            state <= RMW_WRITE;
                        end else begin
                            // Full word committed, zero strobes, or invalid address.
                            s_axi_bresp  <= write_in_range ? AXI_OKAY : AXI_SLVERR;
                            s_axi_bvalid <= 1'b1;
                            aw_pending   <= 1'b0;
                            w_pending    <= 1'b0;
                        end
                    end else if (read_request) begin
                        if (read_in_range) begin
                            state <= READ_DATA;
                        end else begin
                            s_axi_rdata  <= 32'b0;
                            s_axi_rresp  <= AXI_SLVERR;
                            s_axi_rvalid <= 1'b1;
                        end
                    end
                end
                READ_DATA: begin
                    // Q is available after the preceding synchronous read.
                    s_axi_rdata  <= macro_q;
                    s_axi_rresp  <= AXI_OKAY;
                    s_axi_rvalid <= 1'b1;
                    state        <= IDLE;
                end
                RMW_WRITE: begin
                    s_axi_bresp  <= AXI_OKAY;
                    s_axi_bvalid <= 1'b1;
                    aw_pending   <= 1'b0;
                    w_pending    <= 1'b0;
                    state        <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end

endmodule
