// alu_tb.sv




module alu_tb;

    logic [15:0] A, B, Result;
    logic [2:0] ALUControl;
    logic Zero;
    integer errors = 0;

    alu dut(.A(A), .B(B), .ALUControl(ALUControl), .Result(Result), .Zero(Zero));

    // print one value as decimal, hex and binary
    task line(input string name, input [15:0] v);
        $display("   %-8s = %6d   hex %h   bin %b", name, $signed(v), v, v);
    endtask

    // print one whole case (only with +v)
    task show(input [2:0] op, input [15:0] a, b, expected, r, input string verdict);
        string name;
        case (op)
            3'b000: name = "ADD";
            3'b001: name = "SUB";
            3'b010: name = "AND";
            3'b011: name = "OR";
            3'b100: name = "SLT";
            3'b101: name = "MUL";
            default: name = "???";
        endcase
        $display("");
        $display("%s   (op %b)", name, op);
        line("A", a);
        line("B", b);
        line("expected", expected);
        $display("   %-8s = %6d   hex %h   bin %b   %s", "got", $signed(r), r, r, verdict);
    endtask

    task check(input [2:0] op, input [15:0] a, b, expected);
        begin
            ALUControl = op;
            A = a;
            B = b;
            #1;

            if (Result !== expected) begin
                show(op, a, b, expected, Result, "FAIL");
                errors = errors + 1;
            end
            else if ($test$plusargs("v"))      // run with +v to see every case
                show(op, a, b, expected, Result, "PASS");
        end
    endtask

    initial begin
        if ($test$plusargs("v")) $display("           ALU test           ");

        check(3'b000, 5, 7, 12);                     // ADD
        check(3'b000, 16'h7FFF, 1, 16'h8000);        // ADD wraps around
        check(3'b001, 3, 5, 16'hFFFE);               // SUB: 3 - 5 = -2
        check(3'b010, 16'hF0F0, 16'h0FF0, 16'h00F0); // AND
        check(3'b011, 16'hF000, 16'h000F, 16'hF00F); // OR
        check(3'b100, 16'hFFFF, 1, 1);               // SLT: -1 < 1
        check(3'b100, 1, 16'hFFFF, 0);               // SLT: 1 < -1 is false
        check(3'b100, 16'h8000, 1, 1);               // SLT: -32768 < 1
        check(3'b100, 5, 5, 0);                      // SLT: 5 < 5 is false
        check(3'b101, 15, 15, 225);                  // MUL
        check(3'b101, 16'hFFFF, 3, 16'hFFFD);        // MUL: -1 * 3 = -3
        check(3'b001, 7, 7, 0);                      // SUB: 7 - 7 = 0

        if (Zero !== 1'b1) begin
            $display("FAIL: Zero flag");
            errors = errors + 1;
        end
        else if ($test$plusargs("v")) begin
            $display("");
            $display("Zero flag after 7 - 7:  expected 1, got %b   PASS", Zero);
        end

        $display("");
        if (errors == 0)
            $display("ALU TEST PASSED (12 cases + Zero flag)");
        else
            $display("ALU TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule

