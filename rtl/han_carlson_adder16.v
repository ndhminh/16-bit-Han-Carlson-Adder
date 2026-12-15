`timescale 1ns/1ps

module han_carlson_adder16 (
    input  wire [15:0] a,
    input  wire [15:0] b,
    input  wire        cin,
    output wire [15:0] sum,
    output wire        cout
);

    // ---------------------------------------------------------
    // Stage 0: Bitwise Generate and Propagate
    // ---------------------------------------------------------

    wire [15:0] p0;
    wire [15:0] g0;

    assign p0 = a ^ b;
    assign g0 = a & b;

    // Incorporate carry-in into bit 0's generate term.
    wire [15:0] g0_cin;

    assign g0_cin[0] = g0[0] | (p0[0] & cin);

    genvar i;

    generate
        for (i = 1; i < 16; i = i + 1) begin : CIN_PROP
            assign g0_cin[i] = g0[i];
        end
    endgenerate

    // ---------------------------------------------------------
    // Stage 1: Pairwise prefix computation
    // Distance = 1
    // ---------------------------------------------------------

    wire [15:0] p1;
    wire [15:0] g1;

    assign p1[0] = p0[0];
    assign g1[0] = g0_cin[0];

    generate
        for (i = 1; i < 16; i = i + 1) begin : STAGE1

            if (i % 2 == 1) begin

                assign g1[i] =
                    g0_cin[i] |
                    (p0[i] & g0_cin[i-1]);

                assign p1[i] =
                    p0[i] & p0[i-1];

            end
            else begin

                assign g1[i] = g0_cin[i];
                assign p1[i] = p0[i];

            end

        end
    endgenerate

    // ---------------------------------------------------------
    // Stage 2: Sparse prefix computation
    // Distance = 2
    // ---------------------------------------------------------

    wire [15:0] p2;
    wire [15:0] g2;

    generate
        for (i = 0; i < 16; i = i + 1) begin : STAGE2

            if ((i % 2 == 1) && (i >= 3)) begin

                assign g2[i] =
                    g1[i] |
                    (p1[i] & g1[i-2]);

                assign p2[i] =
                    p1[i] & p1[i-2];

            end
            else begin

                assign g2[i] = g1[i];
                assign p2[i] = p1[i];

            end

        end
    endgenerate

    // ---------------------------------------------------------
    // Stage 3: Sparse prefix computation
    // Distance = 4
    // ---------------------------------------------------------

    wire [15:0] p3;
    wire [15:0] g3;

    generate
        for (i = 0; i < 16; i = i + 1) begin : STAGE3

            if ((i % 2 == 1) && (i >= 5)) begin

                assign g3[i] =
                    g2[i] |
                    (p2[i] & g2[i-4]);

                assign p3[i] =
                    p2[i] & p2[i-4];

            end
            else begin

                assign g3[i] = g2[i];
                assign p3[i] = p2[i];

            end

        end
    endgenerate

    // ---------------------------------------------------------
    // Stage 4: Sparse prefix computation
    // Distance = 8
    // ---------------------------------------------------------

    wire [15:0] p4;
    wire [15:0] g4;

    generate
        for (i = 0; i < 16; i = i + 1) begin : STAGE4

            if ((i % 2 == 1) && (i >= 9)) begin

                assign g4[i] =
                    g3[i] |
                    (p3[i] & g3[i-8]);

                assign p4[i] =
                    p3[i] & p3[i-8];

            end
            else begin

                assign g4[i] = g3[i];
                assign p4[i] = p3[i];

            end

        end
    endgenerate

    // ---------------------------------------------------------
    // Stage 5: Final prefix completion
    // Distance = 1
    // ---------------------------------------------------------

    wire [15:0] p5;
    wire [15:0] g5;

    generate
        for (i = 0; i < 16; i = i + 1) begin : STAGE5

            if ((i % 2 == 0) && (i >= 2)) begin

                assign g5[i] =
                    g4[i] |
                    (p4[i] & g4[i-1]);

                assign p5[i] =
                    p4[i] & p4[i-1];

            end
            else begin

                assign g5[i] = g4[i];
                assign p5[i] = p4[i];

            end

        end
    endgenerate

    // ---------------------------------------------------------
    // Carry generation
    // ---------------------------------------------------------

    wire [15:0] carry;

    assign carry[0] = cin;

    generate
        for (i = 1; i < 16; i = i + 1) begin : CARRY_GEN

            assign carry[i] = g5[i-1];

        end
    endgenerate

    assign cout = g5[15];

    // ---------------------------------------------------------
    // Sum generation
    // ---------------------------------------------------------

    assign sum = p0 ^ carry;

endmodule