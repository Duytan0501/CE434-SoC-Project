`timescale 1ns / 1ps
module sha256_axi_wrapper (
    input         clk,
    input         reset,
    input  [31:0] s_axi_awaddr,
    input         s_axi_awvalid,
    output        s_axi_awready,
    input  [31:0] s_axi_wdata,
    input  [ 3:0] s_axi_wstrb,
    input         s_axi_wvalid,
    output        s_axi_wready,
    output [ 1:0] s_axi_bresp,
    output        s_axi_bvalid,
    input         s_axi_bready,
    input  [31:0] s_axi_araddr,
    input         s_axi_arvalid,
    output        s_axi_arready,
    output reg [31:0] s_axi_rdata,
    output     [ 1:0] s_axi_rresp,
    output reg        s_axi_rvalid,
    input             s_axi_rready
);
    reg         core_start;
    reg         core_done;
    reg  [31:0] core_data;
    reg  [ 3:0] core_strb;
    wire [ 2:0] core_hash_rd_addr;
    wire [31:0] core_hash_out_32;
    wire        core_ready_for_input;
    wire        core_hash_valid;
    sha256_top core_inst (
        .clk             (clk),
        .reset             (reset),
        .input_start     (core_start),
        .input_done      (core_done),
        .inp_data        (core_data),
        .inp_strb        (core_strb),
        .hash_rd_addr    (core_hash_rd_addr),
        .hash_out_32     (core_hash_out_32),
        .ready_for_input (core_ready_for_input),
        .hash_valid      (core_hash_valid)
    );
    reg        aw_got;
    reg        w_got;
    reg [ 7:0] aw_addr_r;
    reg [31:0] w_data_r;
    reg [ 3:0] w_strb_r;
    reg        b_vld;
    assign s_axi_awready = !reset && !aw_got && !b_vld;
    assign s_axi_wready  = !reset && !w_got  && !b_vld;
    assign s_axi_bresp   = 2'b00; // OKAY
    assign s_axi_bvalid  = b_vld;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            aw_got     <= 1'b0;
            w_got      <= 1'b0;
            aw_addr_r  <= 8'h00;
            w_data_r   <= 32'd0;
            w_strb_r   <= 4'd0;
            b_vld      <= 1'b0;
            core_start <= 1'b0;
            core_done  <= 1'b0;
            core_data  <= 32'd0;
            core_strb  <= 4'd0;
        end else begin
            core_start <= 1'b0;
            core_done  <= 1'b0;
            core_strb  <= 4'd0;
            if (s_axi_awvalid && s_axi_awready) begin
                aw_addr_r <= s_axi_awaddr[7:0];
                aw_got    <= 1'b1;
            end
            if (s_axi_wvalid && s_axi_wready) begin
                w_data_r <= s_axi_wdata;
                w_strb_r <= s_axi_wstrb;
                w_got    <= 1'b1;
            end
            if (aw_got && w_got && !b_vld) begin
                case (aw_addr_r)
                    8'h00: begin
                        if (w_data_r[0]) core_start <= 1'b1;
                        if (w_data_r[1]) core_done  <= 1'b1;
                    end
                    8'h04: begin
                        core_data <= w_data_r;
                        core_strb <= w_strb_r;
                    end
                    default: ;
                endcase
                b_vld  <= 1'b1;
                aw_got <= 1'b0;
                w_got  <= 1'b0;
            end
            if (b_vld && s_axi_bready) begin
                b_vld <= 1'b0;
            end
        end
    end
    reg       rd_wait;
    reg [7:0] rd_addr_r;
    assign s_axi_arready     = !reset && !rd_wait && !s_axi_rvalid;
    assign s_axi_rresp       = 2'b00; // OKAY
    assign core_hash_rd_addr = (s_axi_arvalid && s_axi_arready) ?
                               s_axi_araddr[4:2] : rd_addr_r[4:2];
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            rd_wait      <= 1'b0;
            rd_addr_r    <= 8'h00;
            s_axi_rdata  <= 32'd0;
            s_axi_rvalid <= 1'b0;
        end else begin
            if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
            end
            if (s_axi_arvalid && s_axi_arready) begin
                rd_addr_r <= s_axi_araddr[7:0];
                rd_wait   <= 1'b1;
            end
            else if (rd_wait) begin
                rd_wait      <= 1'b0;
                s_axi_rvalid <= 1'b1;
                case (rd_addr_r)
                    8'h00: s_axi_rdata <= {30'd0, core_hash_valid, core_ready_for_input};
                    8'h20, 8'h24, 8'h28, 8'h2C,
                    8'h30, 8'h34, 8'h38, 8'h3C: s_axi_rdata <= core_hash_out_32;
                    default: s_axi_rdata <= 32'd0;
                endcase
            end
        end
    end

endmodule
