
`timescale 1ns/1ps

module tb_han_carlson_adder16;
    reg  [15:0] a, b;
    reg         cin;
    wire [15:0] sum;
    wire        cout;

    reg  [16:0] exp;
    integer     err = 0;
    integer     n   = 0;
    integer     seed = 42;
    integer     k;

    han_carlson_adder16 dut (
        .a(a), .b(b), .cin(cin),
        .sum(sum), .cout(cout)
    );

    task run_vec(input [15:0] va, input [15:0] vb, input vc);
        begin
            a = va;
            b = vb;
            cin = vc;
            exp = {1'b0, va} + {1'b0, vb} + {16'b0, vc};
            n = n + 1;
            #10;
            if ({cout, sum} !== exp) begin
                err = err + 1;
                $display("mismatch: a=%h b=%h cin=%b got=%h exp=%h",
                         va, vb, vc, {cout, sum}, exp);
            end
        end
    endtask

    initial begin
        // Record input and output waveforms
        $dumpfile("sim/adder16_waveform.vcd");
        $dumpvars(0, a, b, cin, sum, cout);

        {a, b, cin} = 0;
        #10;

        // Directed test cases
        run_vec(16'h0000, 16'h0000, 1'b0);
        run_vec(16'h0000, 16'h0000, 1'b1);
        run_vec(16'h0001, 16'h0001, 1'b0);
        run_vec(16'h0001, 16'h0001, 1'b1);
        run_vec(16'hffff, 16'h0000, 1'b0);
        run_vec(16'hffff, 16'h0000, 1'b1);
        run_vec(16'hffff, 16'hffff, 1'b0);
        run_vec(16'hffff, 16'hffff, 1'b1);
        run_vec(16'haaaa, 16'h5555, 1'b0);
        run_vec(16'haaaa, 16'h5555, 1'b1);
        run_vec(16'h5555, 16'h5555, 1'b0);
        run_vec(16'h5555, 16'h5555, 1'b1);
        run_vec(16'h8000, 16'h8000, 1'b0);
        run_vec(16'h8000, 16'h8000, 1'b1);
        run_vec(16'h7fff, 16'h0001, 1'b0);
        run_vec(16'h7fff, 16'h0001, 1'b1);
        run_vec(16'h0001, 16'hffff, 1'b0);
        run_vec(16'h0001, 16'hffff, 1'b1);
        run_vec(16'h0001, 16'hfffe, 1'b0);
        run_vec(16'h0001, 16'hfffe, 1'b1);
        run_vec(16'h00ff, 16'h0001, 1'b0);
        run_vec(16'h00ff, 16'h0001, 1'b1);
        run_vec(16'h0fff, 16'h0001, 1'b0);
        run_vec(16'h0fff, 16'h0001, 1'b1);

        // Stop recording before randomized tests
        $dumpoff;

        // 100,000 randomized test cases
        for (k = 0; k < 100000; k = k + 1)
            run_vec($random(seed), $random(seed), $random(seed) & 1'b1);

        $display("done: %0d vectors, %0d errors", n, err);
        $finish;
    end
endmodule