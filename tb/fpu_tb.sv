//


//

module fpu_tb;

    logic [15:0] a, b, y;
    logic FPUOp;
    integer errors = 0;

    fpu dut(.a(a), .b(b), .FPUOp(FPUOp), .y(y));

    // half precision bits -> readable decimal text
    function string val(input [15:0] h);
        integer e;
        real v;
        e = h[14:10];
        if (e == 31)
            return (h[9:0] != 0) ? "NaN" : (h[15] ? "-inf" : "+inf");
        if (e == 0 && h[9:0] == 0)
            return h[15] ? "-0" : "+0";
        if (e == 0)
            v = (h[9:0] / 1024.0) * (2.0 ** (-14));          // subnormal (real value)
        else
            v = (1.0 + h[9:0] / 1024.0) * (2.0 ** (e - 15));
        if (h[15]) v = -v;
        return $sformatf("%0g", v);
    endfunction

    // one row: hex, sign/exponent/fraction bits, decimal value
    task row(input string name, input [15:0] h);
        $display("   %-8s = %h   %b %b %b   = %s", name, h, h[15], h[14:10], h[9:0], val(h));
    endtask

    task check(input op, input [15:0] x, z, expected, input string title);
        begin
            FPUOp = op;
            a = x;
            b = z;
            #1;
            if (y !== expected)
                errors = errors + 1;

            if (y !== expected || $test$plusargs("v")) begin
                $display("");
                $display("%s   %s", op ? "FMUL" : "FADD", title);
                row("a", x);
                row("b", z);
                row("expected", expected);
                $display("   %-8s = %h   %b %b %b   = %s    %s", "got", y, y[15], y[14:10], y[9:0],
                         val(y), (y === expected) ? "PASS" : "FAIL");
            end
        end
    endtask

    initial begin
        if ($test$plusargs("v")) begin
            $display("                   FPU test                ");
            $display("   (bits shown as: sign exponent fraction)");
        end

        check(0, 16'h3C00, 16'h3C00, 16'h4000, "1 + 1 = 2");
        check(0, 16'h3E00, 16'h4000, 16'h4300, "1.5 + 2 = 3.5");
        check(0, 16'h4200, 16'hBC00, 16'h4000, "3 + (-1) = 2");
        check(0, 16'h2E66, 16'h3266, 16'h34CC, "0.1 + 0.2 (rounding)");
        check(0, 16'h3C00, 16'h1000, 16'h3C00, "1 + tiny = 1");
        check(0, 16'h4500, 16'hC500, 16'h0000, "x + (-x) = +0");
        check(0, 16'h8000, 16'h8000, 16'h8000, "-0 + -0 = -0");
        check(0, 16'h0001, 16'h3C00, 16'h3C00, "subnormal counts as 0");
        check(0, 16'h7BFF, 16'h7BFF, 16'h7C00, "max + max = inf (overflow)");
        check(0, 16'h7C00, 16'hFC00, 16'h7E00, "inf - inf = NaN");
        check(1, 16'h3E00, 16'h4000, 16'h4200, "1.5 * 2 = 3");
        check(1, 16'h4100, 16'hC000, 16'hC500, "2.5 * -2 = -5");
        check(1, 16'h0400, 16'h0400, 16'h0000, "tiny * tiny = +0 (underflow)");
        check(1, 16'h8400, 16'h0400, 16'h8000, "-tiny * tiny = -0");
        check(1, 16'h0000, 16'h7C00, 16'h7E00, "0 * inf = NaN");
        check(1, 16'h7E00, 16'h3C00, 16'h7E00, "NaN * 1 = NaN");

        if ($test$plusargs("v")) $display("");
        if (errors == 0)
            $display("FPU TEST PASSED");
        else
            $display("FPU TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule

