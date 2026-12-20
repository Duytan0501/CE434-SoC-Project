`timescale 1ns / 1ps
module timer_axi (
    input             clk,
    input             reset,
    input      [31:0] s_axi_awaddr,
    input             s_axi_awvalid,
    output            s_axi_awready,
    input      [31:0] s_axi_wdata,
    input      [ 3:0] s_axi_wstrb,
    input             s_axi_wvalid,
    output            s_axi_wready,
    output     [ 1:0] s_axi_bresp,
    output            s_axi_bvalid,
    input             s_axi_bready,
    input      [31:0] s_axi_araddr,
    input             s_axi_arvalid,
    output            s_axi_arready,
    output reg [31:0] s_axi_rdata,
    output     [ 1:0] s_axi_rresp,
    output reg        s_axi_rvalid,
    input             s_axi_rready,
    output            timer_irq
);
    reg        timer_en;
    reg        timer_auto_reload;
    reg        timer_irq_en;
    reg        status_timeout;
    reg [31:0] timer_cmp;
    reg [31:0] timer_cnt;
    assign timer_irq = status_timeout && timer_irq_en;
    reg        aw_got;
    reg        w_got;
    reg [ 7:0] aw_addr_r;
    reg [31:0] w_data_r;
    reg [ 3:0] w_strb_r;
    reg        b_vld;
    wire wr_fire = aw_got && w_got && !b_vld;
    wire [31:0] wmask = {{8{w_strb_r[3]}}, {8{w_strb_r[2]}},
                         {8{w_strb_r[1]}}, {8{w_strb_r[0]}}};
    assign s_axi_awready = !reset && !aw_got && !b_vld;
    assign s_axi_wready  = !reset && !w_got  && !b_vld;
    assign s_axi_bresp   = 2'b00;
    assign s_axi_bvalid  = b_vld;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            aw_got            <= 1'b0;
            w_got             <= 1'b0;
            aw_addr_r         <= 8'h00;
            w_data_r          <= 32'd0;
            w_strb_r          <= 4'd0;
            b_vld             <= 1'b0;
            timer_en          <= 1'b0;
            timer_auto_reload <= 1'b0;
            timer_irq_en      <= 1'b0;
            status_timeout    <= 1'b0;
            timer_cmp         <= 32'd0;
            timer_cnt         <= 32'd0;
        end else begin
            if (timer_en) begin
                if (timer_cnt >= timer_cmp) begin
                    status_timeout <= 1'b1;
                    timer_cnt      <= 32'd0;
                    if (!timer_auto_reload)
                        timer_en   <= 1'b0;
                end else begin
                    timer_cnt <= timer_cnt + 32'd1;
                end
            end
            if (s_axi_awvalid && s_axi_awready) begin
                aw_addr_r <= s_axi_awaddr[7:0];
                aw_got    <= 1'b1;
            end
            if (s_axi_wvalid && s_axi_wready) begin
                w_data_r <= s_axi_wdata;
                w_strb_r <= s_axi_wstrb;
                w_got    <= 1'b1;
            end
            if (wr_fire) begin
                case (aw_addr_r)
                    8'h00: begin // CTRL
                        if (w_strb_r[0]) begin
                            timer_en          <= w_data_r[0];
                            timer_auto_reload <= w_data_r[1];
                            timer_irq_en      <= w_data_r[2];
                        end
                    end
                    8'h04: begin 
                        timer_cmp <= (timer_cmp & ~wmask) | (w_data_r & wmask);
                    end
                    8'h08: begin 
                        timer_cnt <= (timer_cnt & ~wmask) | (w_data_r & wmask);
                    end
                    8'h0C: begin 
                        if (w_strb_r[0] && w_data_r[0])
                            status_timeout <= 1'b0;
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
    assign s_axi_arready = !reset && !s_axi_rvalid;
    assign s_axi_rresp   = 2'b00; // OKAY
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            s_axi_rdata  <= 32'd0;
            s_axi_rvalid <= 1'b0;
        end else begin
            if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
            end
            if (s_axi_arvalid && s_axi_arready) begin
                s_axi_rvalid <= 1'b1;
                case (s_axi_araddr[7:0])
                    8'h00:   s_axi_rdata <= {29'd0, timer_irq_en, timer_auto_reload, timer_en};
                    8'h04:   s_axi_rdata <= timer_cmp;
                    8'h08:   s_axi_rdata <= timer_cnt;
                    8'h0C:   s_axi_rdata <= {31'd0, status_timeout};
                    default: s_axi_rdata <= 32'd0;
                endcase
            end
        end
    end
endmodule
