`timescale 1ns/1ps

module tb_han_carlson_adder16;

    reg  [15:0] a;
    reg  [15:0] b;
    reg         cin;

    wire [15:0] sum;
    wire        cout;

    reg  [16:0] expected;

    integer errors;
    integer test_count;
    integer i;

    // DUT
    han_carlson_adder16 dut (
        .a   (a),
        .b   (b),
        .cin (cin),
        .sum (sum),
        .cout(cout)
    );

    // ---------------------------------------------------------
    // Task: test one input vector
    // ---------------------------------------------------------

    task check;
        input [15:0] ta;
        input [15:0] tb;
        input        tc;

        begin

            a   = ta;
            b   = tb;
            cin = tc;

            #10;

            expected = ta + tb + tc;

            test_count = test_count + 1;

            if ({cout, sum} !== expected) begin

                errors = errors + 1;

                $display(
                    "FAIL: A=%h B=%h Cin=%b | Got=%h Expected=%h",
                    ta, tb, tc, {cout, sum}, expected
                );

            end

        end
    endtask

    // ---------------------------------------------------------
    // Main test sequence
    // ---------------------------------------------------------

    initial begin

        errors     = 0;
        test_count = 0;

        a   = 0;
        b   = 0;
        cin = 0;

        // -----------------------------------------------------
        // Directed corner-case tests
        // -----------------------------------------------------

        $display("Starting directed tests...");

        check(16'h0000, 16'h0000, 1'b0);
        check(16'h0000, 16'h0000, 1'b1);

        check(16'h0001, 16'h0001, 1'b0);
        check(16'h0001, 16'h0001, 1'b1);

        check(16'hFFFF, 16'h0000, 1'b0);
        check(16'hFFFF, 16'h0000, 1'b1);

        check(16'hFFFF, 16'hFFFF, 1'b0);
        check(16'hFFFF, 16'hFFFF, 1'b1);

        check(16'hAAAA, 16'h5555, 1'b0);
        check(16'hAAAA, 16'h5555, 1'b1);

        check(16'h5555, 16'h5555, 1'b0);
        check(16'h5555, 16'h5555, 1'b1);

        check(16'h8000, 16'h8000, 1'b0);
        check(16'h8000, 16'h8000, 1'b1);

        check(16'h7FFF, 16'h0001, 1'b0);
        check(16'h7FFF, 16'h0001, 1'b1);

        // -----------------------------------------------------
        // Carry propagation across the entire 16-bit word
        // -----------------------------------------------------

        check(16'h0001, 16'hFFFF, 1'b0);
        check(16'h0001, 16'hFFFF, 1'b1);

        check(16'h0001, 16'hFFFE, 1'b0);
        check(16'h0001, 16'hFFFE, 1'b1);

        check(16'h00FF, 16'h0001, 1'b0);
        check(16'h00FF, 16'h0001, 1'b1);

        check(16'h0FFF, 16'h0001, 1'b0);
        check(16'h0FFF, 16'h0001, 1'b1);

        check(16'h7FFF, 16'h0001, 1'b0);
        check(16'h7FFF, 16'h0001, 1'b1);

        // -----------------------------------------------------
        // Randomized testing
        // -----------------------------------------------------

        $display("Starting randomized tests...");

        for (i = 0; i < 100000; i = i + 1) begin

            check(
                $random,
                $random,
                $random
            );

        end

        // -----------------------------------------------------
        // Results
        // -----------------------------------------------------

        $display("----------------------------------------");
        $display("Total test vectors: %0d", test_count);
        $display("Total errors      : %0d", errors);
        $display("----------------------------------------");

        if (errors == 0) begin

            $display("ALL TESTS PASSED");

        end
        else begin

            $display("TEST FAILED");

        end

        $finish;

    end

endmodule