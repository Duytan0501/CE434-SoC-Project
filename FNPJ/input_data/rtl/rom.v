/*
*/
// =============================================================================
// rom.v – AXI-Lite Read-Only Memory (ROM)
// =============================================================================
// ASIC-clean version:
//   SYNTHESIS path : synthesizable case-statement ROM (generated from rom.hex)
//   Simulation path: $readmemh for flexibility
//
// All inline register initializers removed; reset drives all state registers.
// =============================================================================

`timescale 1ns / 1ps

module rom #(
    parameter MEM_DEPTH = 2048,
    parameter INIT_FILE = "rom.hex"
)(
    input         clk,
    input         reset,

    // AXI-Lite Write Address Channel
    input  [31:0] s_axi_awaddr,
    input         s_axi_awvalid,
    output        s_axi_awready,

    // AXI-Lite Write Data Channel
    input  [31:0] s_axi_wdata,
    input  [ 3:0] s_axi_wstrb,
    input         s_axi_wvalid,
    output        s_axi_wready,

    // AXI-Lite Write Response Channel
    output [ 1:0] s_axi_bresp,
    output        s_axi_bvalid,
    input         s_axi_bready,

    // AXI-Lite Read Address Channel
    input  [31:0] s_axi_araddr,
    input         s_axi_arvalid,
    output        s_axi_arready,

    // AXI-Lite Read Data Channel
    output [31:0] s_axi_rdata,
    output [ 1:0] s_axi_rresp,
    output        s_axi_rvalid,
    input         s_axi_rready
);

    // ============================================================
    // WRITE CHANNEL (ROM is read-only; accept & discard writes)
    // All registers are reset-driven — no inline initializers.
    // ============================================================
    reg aw_pend;
    reg w_pend;
    reg b_vld;

    assign s_axi_awready = !aw_pend;
    assign s_axi_wready  = !w_pend;
    assign s_axi_bresp   = 2'b00;  // OKAY
    assign s_axi_bvalid  = b_vld;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            aw_pend <= 1'b0;
            w_pend  <= 1'b0;
            b_vld   <= 1'b0;
        end else begin
            if (s_axi_awvalid && !aw_pend)
                aw_pend <= 1'b1;

            if (s_axi_wvalid && !w_pend)
                w_pend <= 1'b1;

            if (aw_pend && w_pend && !b_vld) begin
                b_vld   <= 1'b1;
                aw_pend <= 1'b0;
                w_pend  <= 1'b0;
            end

            if (b_vld && s_axi_bready)
                b_vld <= 1'b0;
        end
    end

    // ============================================================
    // READ CHANNEL
    // ============================================================
    // r_valid_r and r_data_r declared here for both paths.
    // In SYNTHESIS: the read FSM is embedded in the case block below.
    // In SIMULATION: $readmemh + array lookup.
    // ============================================================

    reg        r_valid_r;
    reg [31:0] r_data_r;

    assign s_axi_arready = !r_valid_r;
    assign s_axi_rdata   = r_data_r;
    assign s_axi_rresp   = 2'b00;  // OKAY
    assign s_axi_rvalid  = r_valid_r;

`ifdef SYNTHESIS
    // ----------------------------------------------------------------
    // SYNTHESIS PATH: synthesizable ROM via case statement
    // Keep these words synchronized with rom.hex.
    // ----------------------------------------------------------------
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            r_data_r  <= 32'h00000013;
            r_valid_r <= 1'b0;
        end else begin
            if (s_axi_arvalid && !r_valid_r) begin
                r_valid_r <= 1'b1;
                case (s_axi_araddr[$clog2(MEM_DEPTH)+1 : 2])
                                       11'd0: r_data_r <= 32'h00011117;
                    11'd1: r_data_r <= 32'h00010113;
                    11'd2: r_data_r <= 32'h00000297;
                    11'd3: r_data_r <= 32'h7D028293;
                    11'd4: r_data_r <= 32'h00010317;
                    11'd5: r_data_r <= 32'hFF030313;
                    11'd6: r_data_r <= 32'h00010397;
                    11'd7: r_data_r <= 32'hFE838393;
                    11'd8: r_data_r <= 32'h00737C63;
                    11'd9: r_data_r <= 32'h0002AE03;
                    11'd10: r_data_r <= 32'h01C32023;
                    11'd11: r_data_r <= 32'h00428293;
                    11'd12: r_data_r <= 32'h00430313;
                    11'd13: r_data_r <= 32'hFEDFF06F;
                    11'd14: r_data_r <= 32'h00010297;
                    11'd15: r_data_r <= 32'hFC828293;
                    11'd16: r_data_r <= 32'h00010317;
                    11'd17: r_data_r <= 32'hFC030313;
                    11'd18: r_data_r <= 32'h0062F863;
                    11'd19: r_data_r <= 32'h0002A023;
                    11'd20: r_data_r <= 32'h00428293;
                    11'd21: r_data_r <= 32'hFF5FF06F;
                    11'd22: r_data_r <= 32'h00000097;
                    11'd23: r_data_r <= 32'h1D4080E7;
                    11'd24: r_data_r <= 32'h0000006F;
                    11'd25: r_data_r <= 32'h10000737;
                    11'd26: r_data_r <= 32'h00054783;
                    11'd27: r_data_r <= 32'h00079463;
                    11'd28: r_data_r <= 32'h00008067;
                    11'd29: r_data_r <= 32'h00150513;
                    11'd30: r_data_r <= 32'h00F72023;
                    11'd31: r_data_r <= 32'hFEDFF06F;
                    11'd32: r_data_r <= 32'h20000737;
                    11'd33: r_data_r <= 32'h00072783;
                    11'd34: r_data_r <= 32'h0017F793;
                    11'd35: r_data_r <= 32'hFE078CE3;
                    11'd36: r_data_r <= 32'h00008067;
                    11'd37: r_data_r <= 32'hFE010113;
                    11'd38: r_data_r <= 32'h00A12623;
                    11'd39: r_data_r <= 32'h00112E23;
                    11'd40: r_data_r <= 32'h00000097;
                    11'd41: r_data_r <= 32'hFE0080E7;
                    11'd42: r_data_r <= 32'h00C12503;
                    11'd43: r_data_r <= 32'h20000737;
                    11'd44: r_data_r <= 32'h00200793;
                    11'd45: r_data_r <= 32'h00F72023;
                    11'd46: r_data_r <= 32'h00072783;
                    11'd47: r_data_r <= 32'h0027F793;
                    11'd48: r_data_r <= 32'hFE079CE3;
                    11'd49: r_data_r <= 32'h20000737;
                    11'd50: r_data_r <= 32'h00072783;
                    11'd51: r_data_r <= 32'h0027F793;
                    11'd52: r_data_r <= 32'hFE078CE3;
                    11'd53: r_data_r <= 32'h200007B7;
                    11'd54: r_data_r <= 32'hE00006B7;
                    11'd55: r_data_r <= 32'h20000737;
                    11'd56: r_data_r <= 32'h02078793;
                    11'd57: r_data_r <= 32'hFE068693;
                    11'd58: r_data_r <= 32'h04070713;
                    11'd59: r_data_r <= 32'h00D78633;
                    11'd60: r_data_r <= 32'h00C50633;
                    11'd61: r_data_r <= 32'h0007A583;
                    11'd62: r_data_r <= 32'h00062603;
                    11'd63: r_data_r <= 32'h00C59E63;
                    11'd64: r_data_r <= 32'h00478793;
                    11'd65: r_data_r <= 32'hFEE794E3;
                    11'd66: r_data_r <= 32'h00100513;
                    11'd67: r_data_r <= 32'h01C12083;
                    11'd68: r_data_r <= 32'h02010113;
                    11'd69: r_data_r <= 32'h00008067;
                    11'd70: r_data_r <= 32'h00000513;
                    11'd71: r_data_r <= 32'hFF1FF06F;
                    11'd72: r_data_r <= 32'hFD010113;
                    11'd73: r_data_r <= 32'h02912223;
                    11'd74: r_data_r <= 32'h03212023;
                    11'd75: r_data_r <= 32'h01312E23;
                    11'd76: r_data_r <= 32'h01412C23;
                    11'd77: r_data_r <= 32'h01512A23;
                    11'd78: r_data_r <= 32'h01712623;
                    11'd79: r_data_r <= 32'h02112623;
                    11'd80: r_data_r <= 32'h02812423;
                    11'd81: r_data_r <= 32'h01612823;
                    11'd82: r_data_r <= 32'h200007B7;
                    11'd83: r_data_r <= 32'h00100713;
                    11'd84: r_data_r <= 32'h00050A13;
                    11'd85: r_data_r <= 32'h00E7A023;
                    11'd86: r_data_r <= 32'h20000AB7;
                    11'd87: r_data_r <= 32'h00058913;
                    11'd88: r_data_r <= 32'h00060B93;
                    11'd89: r_data_r <= 32'h000A0493;
                    11'd90: r_data_r <= 32'h00000097;
                    11'd91: r_data_r <= 32'hF18080E7;
                    11'd92: r_data_r <= 32'h00000993;
                    11'd93: r_data_r <= 32'h004A8A93;
                    11'd94: r_data_r <= 32'h00498B13;
                    11'd95: r_data_r <= 32'h05697663;
                    11'd96: r_data_r <= 32'h200004B7;
                    11'd97: r_data_r <= 32'h41390933;
                    11'd98: r_data_r <= 32'h00000413;
                    11'd99: r_data_r <= 32'h00748493;
                    11'd100: r_data_r <= 32'h07241C63;
                    11'd101: r_data_r <= 32'h02812403;
                    11'd102: r_data_r <= 32'h02C12083;
                    11'd103: r_data_r <= 32'h02412483;
                    11'd104: r_data_r <= 32'h02012903;
                    11'd105: r_data_r <= 32'h01C12983;
                    11'd106: r_data_r <= 32'h01812A03;
                    11'd107: r_data_r <= 32'h01412A83;
                    11'd108: r_data_r <= 32'h01012B03;
                    11'd109: r_data_r <= 32'h000B8513;
                    11'd110: r_data_r <= 32'h00C12B83;
                    11'd111: r_data_r <= 32'h03010113;
                    11'd112: r_data_r <= 32'h00000317;
                    11'd113: r_data_r <= 32'hED430067;
                    11'd114: r_data_r <= 32'h0004C403;
                    11'd115: r_data_r <= 32'h0014C783;
                    11'd116: r_data_r <= 32'h000B0993;
                    11'd117: r_data_r <= 32'h01841413;
                    11'd118: r_data_r <= 32'h01079793;
                    11'd119: r_data_r <= 32'h00F46433;
                    11'd120: r_data_r <= 32'h0034C783;
                    11'd121: r_data_r <= 32'h00448493;
                    11'd122: r_data_r <= 32'h00F46433;
                    11'd123: r_data_r <= 32'hFFE4C783;
                    11'd124: r_data_r <= 32'h00879793;
                    11'd125: r_data_r <= 32'h00F46433;
                    11'd126: r_data_r <= 32'h00000097;
                    11'd127: r_data_r <= 32'hE88080E7;
                    11'd128: r_data_r <= 32'h008AA023;
                    11'd129: r_data_r <= 32'hF75FF06F;
                    11'd130: r_data_r <= 32'h00000097;
                    11'd131: r_data_r <= 32'hE78080E7;
                    11'd132: r_data_r <= 32'h008987B3;
                    11'd133: r_data_r <= 32'h00FA07B3;
                    11'd134: r_data_r <= 32'h0007C783;
                    11'd135: r_data_r <= 32'h40848AB3;
                    11'd136: r_data_r <= 32'h00140413;
                    11'd137: r_data_r <= 32'h00FA8023;
                    11'd138: r_data_r <= 32'hF69FF06F;
                    11'd139: r_data_r <= 32'hFE010113;
                    11'd140: r_data_r <= 32'h12345737;
                    11'd141: r_data_r <= 32'h000107B7;
                    11'd142: r_data_r <= 32'h00112E23;
                    11'd143: r_data_r <= 32'h00812C23;
                    11'd144: r_data_r <= 32'h00912A23;
                    11'd145: r_data_r <= 32'h01212823;
                    11'd146: r_data_r <= 32'h01312623;
                    11'd147: r_data_r <= 32'h01412423;
                    11'd148: r_data_r <= 32'h67870713;
                    11'd149: r_data_r <= 32'h40E7A023;
                    11'd150: r_data_r <= 32'h4007A683;
                    11'd151: r_data_r <= 32'h04E69063;
                    11'd152: r_data_r <= 32'h00010737;
                    11'd153: r_data_r <= 32'hFAB00693;
                    11'd154: r_data_r <= 32'h40078793;
                    11'd155: r_data_r <= 32'h40D700A3;
                    11'd156: r_data_r <= 32'h0007A703;
                    11'd157: r_data_r <= 32'h1234B7B7;
                    11'd158: r_data_r <= 32'hB7878793;
                    11'd159: r_data_r <= 32'h02F71063;
                    11'd160: r_data_r <= 32'hCAFEC7B7;
                    11'd161: r_data_r <= 32'h00010737;
                    11'd162: r_data_r <= 32'hABE78793;
                    11'd163: r_data_r <= 32'h40F72223;
                    11'd164: r_data_r <= 32'h40470713;
                    11'd165: r_data_r <= 32'h00072703;
                    11'd166: r_data_r <= 32'h14F70263;
                    11'd167: r_data_r <= 32'h00000537;
                    11'd168: r_data_r <= 32'h00000913;
                    11'd169: r_data_r <= 32'h65050513;
                    11'd170: r_data_r <= 32'h00000097;
                    11'd171: r_data_r <= 32'hDBC080E7;
                    11'd172: r_data_r <= 32'h200006B7;
                    11'd173: r_data_r <= 32'h1006A023;
                    11'd174: r_data_r <= 32'h00100613;
                    11'd175: r_data_r <= 32'h10C6A623;
                    11'd176: r_data_r <= 32'h1006A423;
                    11'd177: r_data_r <= 32'h0C800513;
                    11'd178: r_data_r <= 32'h10A6A223;
                    11'd179: r_data_r <= 32'h10868713;
                    11'd180: r_data_r <= 32'h10C6A023;
                    11'd181: r_data_r <= 32'h00072703;
                    11'd182: r_data_r <= 32'h10C68793;
                    11'd183: r_data_r <= 32'h0007A683;
                    11'd184: r_data_r <= 32'h0016F693;
                    11'd185: r_data_r <= 32'hFE068CE3;
                    11'd186: r_data_r <= 32'hFFF70713;
                    11'd187: r_data_r <= 32'h0C600693;
                    11'd188: r_data_r <= 32'h08E6EC63;
                    11'd189: r_data_r <= 32'h20000737;
                    11'd190: r_data_r <= 32'h10072683;
                    11'd191: r_data_r <= 32'h10070713;
                    11'd192: r_data_r <= 32'h08069463;
                    11'd193: r_data_r <= 32'h200006B7;
                    11'd194: r_data_r <= 32'h1086A603;
                    11'd195: r_data_r <= 32'h10868693;
                    11'd196: r_data_r <= 32'h06061C63;
                    11'd197: r_data_r <= 32'h00100613;
                    11'd198: r_data_r <= 32'h00C7A023;
                    11'd199: r_data_r <= 32'h0007A783;
                    11'd200: r_data_r <= 32'h06079463;
                    11'd201: r_data_r <= 32'h0006A023;
                    11'd202: r_data_r <= 32'h200007B7;
                    11'd203: r_data_r <= 32'h06400693;
                    11'd204: r_data_r <= 32'h10D7A223;
                    11'd205: r_data_r <= 32'h00300793;
                    11'd206: r_data_r <= 32'h00F72023;
                    11'd207: r_data_r <= 32'h200007B7;
                    11'd208: r_data_r <= 32'h10C78793;
                    11'd209: r_data_r <= 32'h0007A703;
                    11'd210: r_data_r <= 32'h00177713;
                    11'd211: r_data_r <= 32'hFE070CE3;
                    11'd212: r_data_r <= 32'h00100713;
                    11'd213: r_data_r <= 32'h00E7A023;
                    11'd214: r_data_r <= 32'h200007B7;
                    11'd215: r_data_r <= 32'h10C78793;
                    11'd216: r_data_r <= 32'h0007A703;
                    11'd217: r_data_r <= 32'h00177713;
                    11'd218: r_data_r <= 32'hFE070CE3;
                    11'd219: r_data_r <= 32'h20000737;
                    11'd220: r_data_r <= 32'h10072683;
                    11'd221: r_data_r <= 32'h10072023;
                    11'd222: r_data_r <= 32'h00100713;
                    11'd223: r_data_r <= 32'h00E7A023;
                    11'd224: r_data_r <= 32'h00300793;
                    11'd225: r_data_r <= 32'h06F68463;
                    11'd226: r_data_r <= 32'h00000537;
                    11'd227: r_data_r <= 32'h00000913;
                    11'd228: r_data_r <= 32'h66050513;
                    11'd229: r_data_r <= 32'h00000097;
                    11'd230: r_data_r <= 32'hCD0080E7;
                    11'd231: r_data_r <= 32'h20000737;
                    11'd232: r_data_r <= 32'h20470713;
                    11'd233: r_data_r <= 32'h200007B7;
                    11'd234: r_data_r <= 32'h0F000593;
                    11'd235: r_data_r <= 32'h00B72023;
                    11'd236: r_data_r <= 32'h20078793;
                    11'd237: r_data_r <= 32'h05A00613;
                    11'd238: r_data_r <= 32'h00C7A023;
                    11'd239: r_data_r <= 32'h00072683;
                    11'd240: r_data_r <= 32'h0FF6F693;
                    11'd241: r_data_r <= 32'h02B68A63;
                    11'd242: r_data_r <= 32'h00000493;
                    11'd243: r_data_r <= 32'h00000537;
                    11'd244: r_data_r <= 32'h00000913;
                    11'd245: r_data_r <= 32'h67450513;
                    11'd246: r_data_r <= 32'h0700006F;
                    11'd247: r_data_r <= 32'h00000537;
                    11'd248: r_data_r <= 32'h00100913;
                    11'd249: r_data_r <= 32'h64850513;
                    11'd250: r_data_r <= 32'hEC1FF06F;
                    11'd251: r_data_r <= 32'h00000537;
                    11'd252: r_data_r <= 32'h65850513;
                    11'd253: r_data_r <= 32'hFA1FF06F;
                    11'd254: r_data_r <= 32'h0007A683;
                    11'd255: r_data_r <= 32'h0FF6F693;
                    11'd256: r_data_r <= 32'hFCC694E3;
                    11'd257: r_data_r <= 32'h0FF00613;
                    11'd258: r_data_r <= 32'h00C72023;
                    11'd259: r_data_r <= 32'h0A500693;
                    11'd260: r_data_r <= 32'h00D7A023;
                    11'd261: r_data_r <= 32'h00072703;
                    11'd262: r_data_r <= 32'h00C77733;
                    11'd263: r_data_r <= 32'hFAC716E3;
                    11'd264: r_data_r <= 32'h0007A783;
                    11'd265: r_data_r <= 32'h00C7F7B3;
                    11'd266: r_data_r <= 32'hFAD790E3;
                    11'd267: r_data_r <= 32'h200007B7;
                    11'd268: r_data_r <= 32'h2087A483;
                    11'd269: r_data_r <= 32'h03C00793;
                    11'd270: r_data_r <= 32'h0FF4F493;
                    11'd271: r_data_r <= 32'hF8F498E3;
                    11'd272: r_data_r <= 32'h00000537;
                    11'd273: r_data_r <= 32'h66850513;
                    11'd274: r_data_r <= 32'h00000097;
                    11'd275: r_data_r <= 32'hC1C080E7;
                    11'd276: r_data_r <= 32'h00000437;
                    11'd277: r_data_r <= 32'h6A040413;
                    11'd278: r_data_r <= 32'h0044D793;
                    11'd279: r_data_r <= 32'h00F407B3;
                    11'd280: r_data_r <= 32'h0007C783;
                    11'd281: r_data_r <= 32'h00F4F493;
                    11'd282: r_data_r <= 32'h100009B7;
                    11'd283: r_data_r <= 32'h009404B3;
                    11'd284: r_data_r <= 32'h00F9A023;
                    11'd285: r_data_r <= 32'h0004C783;
                    11'd286: r_data_r <= 32'h00000537;
                    11'd287: r_data_r <= 32'h68050513;
                    11'd288: r_data_r <= 32'h00F9A023;
                    11'd289: r_data_r <= 32'h00000097;
                    11'd290: r_data_r <= 32'hBE0080E7;
                    11'd291: r_data_r <= 32'h00000537;
                    11'd292: r_data_r <= 32'h68450513;
                    11'd293: r_data_r <= 32'h00000097;
                    11'd294: r_data_r <= 32'hBD0080E7;
                    11'd295: r_data_r <= 32'h01440613;
                    11'd296: r_data_r <= 32'h00B00593;
                    11'd297: r_data_r <= 32'h03440513;
                    11'd298: r_data_r <= 32'h00000097;
                    11'd299: r_data_r <= 32'hC78080E7;
                    11'd300: r_data_r <= 32'h00050493;
                    11'd301: r_data_r <= 32'h04600793;
                    11'd302: r_data_r <= 32'h00050663;
                    11'd303: r_data_r <= 32'h00090493;
                    11'd304: r_data_r <= 32'h05000793;
                    11'd305: r_data_r <= 32'h00F9A023;
                    11'd306: r_data_r <= 32'h04040613;
                    11'd307: r_data_r <= 32'h00800593;
                    11'd308: r_data_r <= 32'h06040513;
                    11'd309: r_data_r <= 32'h00000097;
                    11'd310: r_data_r <= 32'hC4C080E7;
                    11'd311: r_data_r <= 32'h00050913;
                    11'd312: r_data_r <= 32'h04600793;
                    11'd313: r_data_r <= 32'h00050663;
                    11'd314: r_data_r <= 32'h00048913;
                    11'd315: r_data_r <= 32'h05000793;
                    11'd316: r_data_r <= 32'h100009B7;
                    11'd317: r_data_r <= 32'h00F9A023;
                    11'd318: r_data_r <= 32'h06C40613;
                    11'd319: r_data_r <= 32'h00D00593;
                    11'd320: r_data_r <= 32'h08C40513;
                    11'd321: r_data_r <= 32'h00000097;
                    11'd322: r_data_r <= 32'hC1C080E7;
                    11'd323: r_data_r <= 32'h00050493;
                    11'd324: r_data_r <= 32'h04600793;
                    11'd325: r_data_r <= 32'h00050663;
                    11'd326: r_data_r <= 32'h00090493;
                    11'd327: r_data_r <= 32'h05000793;
                    11'd328: r_data_r <= 32'h00F9A023;
                    11'd329: r_data_r <= 32'h00100713;
                    11'd330: r_data_r <= 32'h200007B7;
                    11'd331: r_data_r <= 32'h00E7A023;
                    11'd332: r_data_r <= 32'h200009B7;
                    11'd333: r_data_r <= 32'h61616A37;
                    11'd334: r_data_r <= 32'h00000097;
                    11'd335: r_data_r <= 32'hB48080E7;
                    11'd336: r_data_r <= 32'h0FA00913;
                    11'd337: r_data_r <= 32'h00498993;
                    11'd338: r_data_r <= 32'h161A0A13;
                    11'd339: r_data_r <= 32'h00000097;
                    11'd340: r_data_r <= 32'hB34080E7;
                    11'd341: r_data_r <= 32'hFFF90913;
                    11'd342: r_data_r <= 32'h0149A023;
                    11'd343: r_data_r <= 32'hFE0918E3;
                    11'd344: r_data_r <= 32'h09C40513;
                    11'd345: r_data_r <= 32'h00000097;
                    11'd346: r_data_r <= 32'hB30080E7;
                    11'd347: r_data_r <= 32'h00050913;
                    11'd348: r_data_r <= 32'h04600793;
                    11'd349: r_data_r <= 32'h00050663;
                    11'd350: r_data_r <= 32'h00048913;
                    11'd351: r_data_r <= 32'h05000793;
                    11'd352: r_data_r <= 32'h100009B7;
                    11'd353: r_data_r <= 32'h00F9A023;
                    11'd354: r_data_r <= 32'h0BC40613;
                    11'd355: r_data_r <= 32'h00000593;
                    11'd356: r_data_r <= 32'h00000513;
                    11'd357: r_data_r <= 32'h00000097;
                    11'd358: r_data_r <= 32'hB8C080E7;
                    11'd359: r_data_r <= 32'h00050493;
                    11'd360: r_data_r <= 32'h04600793;
                    11'd361: r_data_r <= 32'h00050663;
                    11'd362: r_data_r <= 32'h00090493;
                    11'd363: r_data_r <= 32'h05000793;
                    11'd364: r_data_r <= 32'h00F9A023;
                    11'd365: r_data_r <= 32'h0DC40613;
                    11'd366: r_data_r <= 32'h03800593;
                    11'd367: r_data_r <= 32'h0FC40513;
                    11'd368: r_data_r <= 32'h00000097;
                    11'd369: r_data_r <= 32'hB60080E7;
                    11'd370: r_data_r <= 32'h04600713;
                    11'd371: r_data_r <= 32'h00050663;
                    11'd372: r_data_r <= 32'h00048513;
                    11'd373: r_data_r <= 32'h05000713;
                    11'd374: r_data_r <= 32'h100007B7;
                    11'd375: r_data_r <= 32'h00E7A023;
                    11'd376: r_data_r <= 32'h00A00713;
                    11'd377: r_data_r <= 32'h20000437;
                    11'd378: r_data_r <= 32'h00E7A023;
                    11'd379: r_data_r <= 32'h20040413;
                    11'd380: r_data_r <= 32'h04050063;
                    11'd381: r_data_r <= 32'h00000537;
                    11'd382: r_data_r <= 32'h68C50513;
                    11'd383: r_data_r <= 32'h00000097;
                    11'd384: r_data_r <= 32'hA68080E7;
                    11'd385: r_data_r <= 32'h0AA00793;
                    11'd386: r_data_r <= 32'h01C12083;
                    11'd387: r_data_r <= 32'h00F42023;
                    11'd388: r_data_r <= 32'h01812403;
                    11'd389: r_data_r <= 32'h01412483;
                    11'd390: r_data_r <= 32'h01012903;
                    11'd391: r_data_r <= 32'h00C12983;
                    11'd392: r_data_r <= 32'h00812A03;
                    11'd393: r_data_r <= 32'h00000513;
                    11'd394: r_data_r <= 32'h02010113;
                    11'd395: r_data_r <= 32'h00008067;
                    11'd396: r_data_r <= 32'h00000537;
                    11'd397: r_data_r <= 32'h69850513;
                    11'd398: r_data_r <= 32'h00000097;
                    11'd399: r_data_r <= 32'hA2C080E7;
                    11'd400: r_data_r <= 32'h0EE00793;
                    11'd401: r_data_r <= 32'hFC5FF06F;
                    11'd402: r_data_r <= 32'h3A4D4152;
                    11'd403: r_data_r <= 32'h000A4B4F;
                    11'd404: r_data_r <= 32'h3A4D4152;
                    11'd405: r_data_r <= 32'h000A4C46;
                    11'd406: r_data_r <= 32'h3A524D54;
                    11'd407: r_data_r <= 32'h000A4B4F;
                    11'd408: r_data_r <= 32'h3A524D54;
                    11'd409: r_data_r <= 32'h000A4C46;
                    11'd410: r_data_r <= 32'h4F495047;
                    11'd411: r_data_r <= 32'h284B4F3A;
                    11'd412: r_data_r <= 32'h00000000;
                    11'd413: r_data_r <= 32'h4F495047;
                    11'd414: r_data_r <= 32'h284C463A;
                    11'd415: r_data_r <= 32'h00000000;
                    11'd416: r_data_r <= 32'h00000A29;
                    11'd417: r_data_r <= 32'h3A414853;
                    11'd418: r_data_r <= 32'h00000000;
                    11'd419: r_data_r <= 32'h204C4C41;
                    11'd420: r_data_r <= 32'h53534150;
                    11'd421: r_data_r <= 32'h0000000A;
                    11'd422: r_data_r <= 32'h4C494146;
                    11'd423: r_data_r <= 32'h0000000A;
                    11'd424: r_data_r <= 32'h33323130;
                    11'd425: r_data_r <= 32'h37363534;
                    11'd426: r_data_r <= 32'h62613938;
                    11'd427: r_data_r <= 32'h66656463;
                    11'd428: r_data_r <= 32'h00000000;
                    11'd429: r_data_r <= 32'h920C567A;
                    11'd430: r_data_r <= 32'hF0B7856F;
                    11'd431: r_data_r <= 32'h601B3B9B;
                    11'd432: r_data_r <= 32'h5E31FD8D;
                    11'd433: r_data_r <= 32'hFBF4C865;
                    11'd434: r_data_r <= 32'h8514D672;
                    11'd435: r_data_r <= 32'h818B5E10;
                    11'd436: r_data_r <= 32'hDC7EA28B;
                    11'd437: r_data_r <= 32'h5F696F74;
                    11'd438: r_data_r <= 32'h5F756579;
                    11'd439: r_data_r <= 32'h00746975;
                    11'd440: r_data_r <= 32'h1C241145;
                    11'd441: r_data_r <= 32'hF61FECC7;
                    11'd442: r_data_r <= 32'hE5FB3D28;
                    11'd443: r_data_r <= 32'h11558E68;
                    11'd444: r_data_r <= 32'hB589548A;
                    11'd445: r_data_r <= 32'h671F5AD6;
                    11'd446: r_data_r <= 32'hD8B19B49;
                    11'd447: r_data_r <= 32'h7539648B;
                    11'd448: r_data_r <= 32'h706E6174;
                    11'd449: r_data_r <= 32'h7A646F72;
                    11'd450: r_data_r <= 32'h00000000;
                    11'd451: r_data_r <= 32'hAF7B2255;
                    11'd452: r_data_r <= 32'h6046C054;
                    11'd453: r_data_r <= 32'hAEAF26C2;
                    11'd454: r_data_r <= 32'h43188CBE;
                    11'd455: r_data_r <= 32'h9723544C;
                    11'd456: r_data_r <= 32'hF03CCC7A;
                    11'd457: r_data_r <= 32'h79916CB9;
                    11'd458: r_data_r <= 32'hC56B01D3;
                    11'd459: r_data_r <= 32'h63616874;
                    11'd460: r_data_r <= 32'h626F6D6F;
                    11'd461: r_data_r <= 32'h6D6F6869;
                    11'd462: r_data_r <= 32'h00000065;
                    11'd463: r_data_r <= 32'h41EDECE4;
                    11'd464: r_data_r <= 32'h2D63E8D9;
                    11'd465: r_data_r <= 32'hBF515A9B;
                    11'd466: r_data_r <= 32'hA6932E1C;
                    11'd467: r_data_r <= 32'h20CBC9F5;
                    11'd468: r_data_r <= 32'hA5D13464;
                    11'd469: r_data_r <= 32'h5ADB5DB1;
                    11'd470: r_data_r <= 32'hB9737EA3;
                    11'd471: r_data_r <= 32'hE3B0C442;
                    11'd472: r_data_r <= 32'h98FC1C14;
                    11'd473: r_data_r <= 32'h9AFBF4C8;
                    11'd474: r_data_r <= 32'h996FB924;
                    11'd475: r_data_r <= 32'h27AE41E4;
                    11'd476: r_data_r <= 32'h649B934C;
                    11'd477: r_data_r <= 32'hA495991B;
                    11'd478: r_data_r <= 32'h7852B855;
                    11'd479: r_data_r <= 32'h248D6A61;
                    11'd480: r_data_r <= 32'hD20638B8;
                    11'd481: r_data_r <= 32'hE5C02693;
                    11'd482: r_data_r <= 32'h0C3E6039;
                    11'd483: r_data_r <= 32'hA33CE459;
                    11'd484: r_data_r <= 32'h64FF2167;
                    11'd485: r_data_r <= 32'hF6ECEDD4;
                    11'd486: r_data_r <= 32'h19DB06C1;
                    11'd487: r_data_r <= 32'h64636261;
                    11'd488: r_data_r <= 32'h65646362;
                    11'd489: r_data_r <= 32'h66656463;
                    11'd490: r_data_r <= 32'h67666564;
                    11'd491: r_data_r <= 32'h68676665;
                    11'd492: r_data_r <= 32'h69686766;
                    11'd493: r_data_r <= 32'h6A696867;
                    11'd494: r_data_r <= 32'h6B6A6968;
                    11'd495: r_data_r <= 32'h6C6B6A69;
                    11'd496: r_data_r <= 32'h6D6C6B6A;
                    11'd497: r_data_r <= 32'h6E6D6C6B;
                    11'd498: r_data_r <= 32'h6F6E6D6C;
                    11'd499: r_data_r <= 32'h706F6E6D;
                    11'd500: r_data_r <= 32'h71706F6E;
                    11'd501: r_data_r <= 32'h00000000;
                    default: r_data_r <= 32'h00000013; // NOP
                endcase
            end
            if (r_valid_r && s_axi_rready)
                r_valid_r <= 1'b0;
        end
    end

`else
    // ----------------------------------------------------------------
    // SIMULATION PATH: load from hex file via $readmemh
    // ----------------------------------------------------------------
    reg [31:0] mem [0:MEM_DEPTH-1];
    integer i;

    initial begin : rom_init
        reg [1023:0] rom_path;

        // Fill with NOPs first
        for (i = 0; i < MEM_DEPTH; i = i + 1)
            mem[i] = 32'h00000013;

        // Allow override via plusarg, otherwise use parameter
        if ($value$plusargs("romhex=%s", rom_path)) begin
            $readmemh(rom_path, mem);
            $display("[ROM] loaded from plusarg: %0s", rom_path);
        end else if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, mem);
            $display("[ROM] loaded from parameter: %s", INIT_FILE);
        end else begin
            $display("[ROM] WARNING: ROM contains NOPs only");
        end
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            r_valid_r <= 1'b0;
            r_data_r  <= 32'h00000013;
        end else begin
            if (s_axi_arvalid && !r_valid_r) begin
                r_data_r  <= mem[s_axi_araddr[$clog2(MEM_DEPTH)+1 : 2]];
                r_valid_r <= 1'b1;
            end
            if (r_valid_r && s_axi_rready)
                r_valid_r <= 1'b0;
        end
    end
`endif

endmodule
