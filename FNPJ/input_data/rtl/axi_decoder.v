/*
MODULE OVERVIEW
---------------
This module is a simple **AXI address decoder** used inside a small SoC.

In a System-on-Chip (SoC), the CPU communicates with memories and peripherals
through a shared bus (in this project, an AXI-Lite style bus).

Each device is assigned a **range of memory addresses**. When the CPU accesses
an address, the interconnect must determine **which device should receive
the request**.

This module performs that job.

It checks the address and generates a **one-hot select signal** indicating
which slave device should handle the transaction.

Think of this module as a **traffic controller** for the bus.

Example flow:

CPU issues address → decoder checks address → correct slave selected

For example:

Address = 0x00000010 → ROM selected  
Address = 0x00012000 → SRAM selected  
Address = 0x10000004 → UART selected
Address = 0x20000080 → SHA-256 selected
Address = 0x20000100 → Timer selected
Address = 0x20000200 → GPIO selected

This decoder is used by the **AXI-Lite interconnect** to route read/write
transactions from the CPU to the correct peripheral
*/  
// =============================================================================
// axi_decoder.v - Combinational Address Decoder (1-of-6)
// =============================================================================
// Memory Map:
//   Slave 0 (ROM)     : 0x0000_0000 - 0x0000_FFFF  (sel = 6'b00_0001)
//   Slave 1 (SRAM)    : 0x0001_0000 - 0x0001_FFFF  (sel = 6'b00_0010)
//   Slave 2 (UART)    : 0x1000_0000 - 0x1000_000F  (sel = 6'b00_0100)
//   Slave 3 (SHA-256) : 0x2000_0000 - 0x2000_00FF  (sel = 6'b00_1000)
//   Slave 4 (Timer)   : 0x2000_0100 - 0x2000_01FF  (sel = 6'b01_0000)
//   Slave 5 (GPIO)    : 0x2000_0200 - 0x2000_02FF  (sel = 6'b10_0000)
//   Default           : fall-through -> ROM        (sel = 6'b00_0001)
// =============================================================================

`timescale 1ns / 1ps

module axi_decoder (
    input      [31:0] addr,
    output reg [ 5:0] sel
);

    always @(*) begin
        casez (addr)
            32'h0000_????: sel = 6'b00_0001; // S0: ROM
            32'h0001_????: sel = 6'b00_0010; // S1: SRAM
            32'h1000_000?: sel = 6'b00_0100; // S2: UART
            32'h2000_00??: sel = 6'b00_1000; // S3: SHA-256
            32'h2000_01??: sel = 6'b01_0000; // S4: Timer
            32'h2000_02??: sel = 6'b10_0000; // S5: GPIO
            default:       sel = 6'b00_0001; // Fall-through -> ROM (tranh treo bus)
        endcase
    end

endmodule
