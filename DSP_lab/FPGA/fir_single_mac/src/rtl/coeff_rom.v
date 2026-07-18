// Auto-generated FIR coefficients ROM
// Cutoff: 1000Hz, FS: 100000Hz

module coeff_rom (
    input  wire [6:0]  addr, // 0 to 99 needs 7 bits
    output reg signed [16:0] data
);

    always @(*) begin
        case(addr)
            7'd0: data = 17'h00000;
            7'd1: data = 17'h00001;
            7'd2: data = 17'h00002;
            7'd3: data = 17'h00003;
            7'd4: data = 17'h00004;
            7'd5: data = 17'h00005;
            7'd6: data = 17'h00006;
            7'd7: data = 17'h00008;
            7'd8: data = 17'h0000b;
            7'd9: data = 17'h0000d;
            7'd10: data = 17'h00010;
            7'd11: data = 17'h00014;
            7'd12: data = 17'h00018;
            7'd13: data = 17'h0001d;
            7'd14: data = 17'h00023;
            7'd15: data = 17'h00029;
            7'd16: data = 17'h0002f;
            7'd17: data = 17'h00037;
            7'd18: data = 17'h0003f;
            7'd19: data = 17'h00048;
            7'd20: data = 17'h00052;
            7'd21: data = 17'h0005c;
            7'd22: data = 17'h00067;
            7'd23: data = 17'h00072;
            7'd24: data = 17'h0007e;
            7'd25: data = 17'h0008b;
            7'd26: data = 17'h00098;
            7'd27: data = 17'h000a5;
            7'd28: data = 17'h000b3;
            7'd29: data = 17'h000c1;
            7'd30: data = 17'h000cf;
            7'd31: data = 17'h000dd;
            7'd32: data = 17'h000eb;
            7'd33: data = 17'h000f9;
            7'd34: data = 17'h00107;
            7'd35: data = 17'h00115;
            7'd36: data = 17'h00122;
            7'd37: data = 17'h0012f;
            7'd38: data = 17'h0013b;
            7'd39: data = 17'h00147;
            7'd40: data = 17'h00152;
            7'd41: data = 17'h0015c;
            7'd42: data = 17'h00165;
            7'd43: data = 17'h0016d;
            7'd44: data = 17'h00174;
            7'd45: data = 17'h0017a;
            7'd46: data = 17'h0017f;
            7'd47: data = 17'h00182;
            7'd48: data = 17'h00185;
            7'd49: data = 17'h00186;
            7'd50: data = 17'h00186;
            7'd51: data = 17'h00185;
            7'd52: data = 17'h00182;
            7'd53: data = 17'h0017f;
            7'd54: data = 17'h0017a;
            7'd55: data = 17'h00174;
            7'd56: data = 17'h0016d;
            7'd57: data = 17'h00165;
            7'd58: data = 17'h0015c;
            7'd59: data = 17'h00152;
            7'd60: data = 17'h00147;
            7'd61: data = 17'h0013b;
            7'd62: data = 17'h0012f;
            7'd63: data = 17'h00122;
            7'd64: data = 17'h00115;
            7'd65: data = 17'h00107;
            7'd66: data = 17'h000f9;
            7'd67: data = 17'h000eb;
            7'd68: data = 17'h000dd;
            7'd69: data = 17'h000cf;
            7'd70: data = 17'h000c1;
            7'd71: data = 17'h000b3;
            7'd72: data = 17'h000a5;
            7'd73: data = 17'h00098;
            7'd74: data = 17'h0008b;
            7'd75: data = 17'h0007e;
            7'd76: data = 17'h00072;
            7'd77: data = 17'h00067;
            7'd78: data = 17'h0005c;
            7'd79: data = 17'h00052;
            7'd80: data = 17'h00048;
            7'd81: data = 17'h0003f;
            7'd82: data = 17'h00037;
            7'd83: data = 17'h0002f;
            7'd84: data = 17'h00029;
            7'd85: data = 17'h00023;
            7'd86: data = 17'h0001d;
            7'd87: data = 17'h00018;
            7'd88: data = 17'h00014;
            7'd89: data = 17'h00010;
            7'd90: data = 17'h0000d;
            7'd91: data = 17'h0000b;
            7'd92: data = 17'h00008;
            7'd93: data = 17'h00006;
            7'd94: data = 17'h00005;
            7'd95: data = 17'h00004;
            7'd96: data = 17'h00003;
            7'd97: data = 17'h00002;
            7'd98: data = 17'h00001;
            7'd99: data = 17'h00000;
            default: data = 17'h00000;
        endcase
    end
endmodule
