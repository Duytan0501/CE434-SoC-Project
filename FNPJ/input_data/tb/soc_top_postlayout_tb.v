`timescale 1ns / 1ps

module soc_top_postlayout_tb;
    reg        clk;
    reg        reset;
    wire       uart_tx;
    reg        uart_rx;
    reg  [7:0] gpio_in;
    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;

    reg saw_gpio_step1;
    reg saw_gpio_step2;

    top dut (
        .clk      (clk),
        .reset    (reset),
        .uart_tx  (uart_tx),
        .uart_rx  (uart_rx),
        .gpio_in  (gpio_in),
        .gpio_out (gpio_out),
        .gpio_oe  (gpio_oe)
    );

    wire [7:0] mon_byte;
    wire       mon_valid;

    uart_rx #(
        .CLK_FREQ  (50_000_000),
        .BAUD_RATE (115_200)
    ) u_uart_mon (
        .clk        (clk),
        .reset      (reset),
        .rx         (uart_tx),
        .data_out   (mon_byte),
        .data_valid (mon_valid)
    );

    always @(posedge clk) begin
        if (!reset && mon_valid) begin
            $write("%c", mon_byte);
            $fflush();
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            saw_gpio_step1 <= 1'b0;
            saw_gpio_step2 <= 1'b0;
        end else begin
            if (gpio_oe === 8'hF0 && gpio_out === 8'h5A) saw_gpio_step1 <= 1'b1;
            if (gpio_oe === 8'hFF && gpio_out === 8'hA5) saw_gpio_step2 <= 1'b1;
        end
    end

    initial clk = 1'b0;
    always #10 clk = ~clk;

`ifdef SDF_FILE
    initial begin
        $display("[TB] Annotating SDF: %s", `SDF_FILE);
        $sdf_annotate(`SDF_FILE, dut, , "log/sdf_annotate.log", "MAXIMUM");
    end
`endif

    initial begin
        reset   = 1'b1;
        uart_rx = 1'b1;
        gpio_in = 8'h3C;

        repeat (10) @(negedge clk);
        reset = 1'b0;
        $display("[TB] Reset released, running Post-Layout SDF SoC firmware...\n");

        fork
            begin : wait_done
                wait (gpio_out === 8'hAA || gpio_out === 8'hEE);
                repeat (15_000) @(posedge clk);
                $display("\n[TB] Hardware Pin Check:");
                $display("  GPIO Step1 (OE=f0, OUT=5a) observed : %s", saw_gpio_step1 ? "YES" : "NO");
                $display("  GPIO Step2 (OE=ff, OUT=a5) observed : %s", saw_gpio_step2 ? "YES" : "NO");
                $display("  Final pins: gpio_out=0x%02h, gpio_oe=0x%02h", gpio_out, gpio_oe);
                if (gpio_out === 8'hAA && saw_gpio_step1 && saw_gpio_step2)
                    $display("[TB] FINAL VERDICT: ALL PASS (time=%0t)", $time);
                else
                    $display("[TB] FINAL VERDICT: FAILED (time=%0t)", $time);
                $finish;
            end

            begin : watchdog
                repeat (2_000_000) @(posedge clk);
                $display("\n[TB] ERROR: Simulation TIMEOUT! (gpio_out=0x%02h)", gpio_out);
                $finish;
            end
        join
    end
endmodule
