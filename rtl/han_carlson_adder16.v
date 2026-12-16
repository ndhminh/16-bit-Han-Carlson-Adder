`timescale 1ns/1ps

module han_carlson_adder16 (
    input  [15:0] a,
    input  [15:0] b,
    input         cin,
    output [15:0] sum,
    output        cout
);
    wire [15:0] p0 = a ^ b;
    wire [15:0] g0 = a & b;

    // Fold cin into bit 0 so prefix stages propagate carry-in directly
    wire [15:0] g0_c = {(g0[15:1]), (g0[0] | (p0[0] & cin))};

    // Stage 1: distance 1 on odd bits
    wire [15:0] p1, g1;
    assign {p1[0], g1[0]} = {p0[0], g0_c[0]};
    genvar i;
    generate
        for (i = 1; i < 16; i = i + 1) begin : st1
            if (i[0]) begin
                assign g1[i] = g0_c[i] | (p0[i] & g0_c[i-1]);
                assign p1[i] = p0[i] & p0[i-1];
            end else begin
                assign {g1[i], p1[i]} = {g0_c[i], p0[i]};
            end
        end
    endgenerate

    // Stage 2: distance 2 on odd bits
    wire [15:0] p2, g2;
    generate
        for (i = 0; i < 16; i = i + 1) begin : st2
            if (i[0] && (i >= 3)) begin
                assign g2[i] = g1[i] | (p1[i] & g1[i-2]);
                assign p2[i] = p1[i] & p1[i-2];
            end else begin
                assign {g2[i], p2[i]} = {g1[i], p1[i]};
            end
        end
    endgenerate

    // Stage 3: distance 4 on odd bits
    wire [15:0] p3, g3;
    generate
        for (i = 0; i < 16; i = i + 1) begin : st3
            if (i[0] && (i >= 5)) begin
                assign g3[i] = g2[i] | (p2[i] & g2[i-4]);
                assign p3[i] = p2[i] & p2[i-4];
            end else begin
                assign {g3[i], p3[i]} = {g2[i], p2[i]};
            end
        end
    endgenerate

    // Stage 4: distance 8 on odd bits
    wire [15:0] p4, g4;
    generate
        for (i = 0; i < 16; i = i + 1) begin : st4
            if (i[0] && (i >= 9)) begin
                assign g4[i] = g3[i] | (p3[i] & g3[i-8]);
                assign p4[i] = p3[i] & p3[i-8];
            end else begin
                assign {g4[i], p4[i]} = {g3[i], p3[i]};
            end
        end
    endgenerate

    // Stage 5: fill even bits from odd prefix to the left
    wire [15:0] g5;
    generate
        for (i = 0; i < 16; i = i + 1) begin : st5
            if (!i[0] && (i >= 2)) begin
                assign g5[i] = g4[i] | (p4[i] & g4[i-1]);
            end else begin
                assign g5[i] = g4[i];
            end
        end
    endgenerate

    assign sum  = p0 ^ {g5[14:0], cin};
    assign cout = g5[15];
endmodule