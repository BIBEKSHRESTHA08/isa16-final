// registers testbench




module regfile_tb;

    logic clk = 0, resetn, RegWrite;
    logic [2:0] ReadReg1, ReadReg2, WriteReg;
    logic [15:0] WriteData, ReadData1, ReadData2;
    integer errors = 0;

    regfile dut(.clk(clk), .resetn(resetn), .RegWrite(RegWrite),
                .ReadReg1(ReadReg1), .ReadReg2(ReadReg2), .WriteReg(WriteReg),
                .WriteData(WriteData), .ReadData1(ReadData1), .ReadData2(ReadData2));

    always #5 clk = ~clk;

    // print a step title (only with +v)
    task step(input string text);
        if ($test$plusargs("v")) begin
            $display("");
            $display("%s", text);
        end
    endtask

    task write_reg(input [2:0] r, input [15:0] value);
        begin
            if ($test$plusargs("v"))
                $display("   write R%0d <- %h  (RegWrite = 1, clock edge)", r, value);
            RegWrite = 1;
            WriteReg = r;
            WriteData = value;
            @(posedge clk); #1;
            RegWrite = 0;
        end
    endtask

    task check_reg(input [2:0] r, input [15:0] expected);
        begin
            ReadReg1 = r;
            ReadReg2 = r;
            #1;
            if (ReadData1 !== expected || ReadData2 !== expected) begin
                $display("   R%0d   expected %h   port1 %h   port2 %h   FAIL",
                         r, expected, ReadData1, ReadData2);
                errors = errors + 1;
            end
            else if ($test$plusargs("v"))
                $display("   R%0d   expected %h (%b)   port1 %h   port2 %h   PASS",
                         r, expected, expected, ReadData1, ReadData2);
        end
    endtask

    initial begin
        if ($test$plusargs("v")) $display("                  Register file test           ");

        RegWrite = 0; WriteReg = 0; WriteData = 0; ReadReg1 = 0; ReadReg2 = 0;
        resetn = 0; #12; resetn = 1;

        step("1. After reset every register is 0");
        check_reg(3, 0);

        step("2. Write R1 and R7, and try to write R0");
        write_reg(1, 16'h1234);
        write_reg(7, 16'hBEEF);
        write_reg(0, 16'hFFFF);             // R0 must ignore this
        check_reg(1, 16'h1234);
        check_reg(7, 16'hBEEF);
        check_reg(0, 0);

        step("3. RegWrite = 0: R1 must not change");
        if ($test$plusargs("v"))
            $display("   try R1 <- 5555 with RegWrite = 0");
        WriteReg = 1; WriteData = 16'h5555; // RegWrite = 0, so R1 must not change
        @(posedge clk); #1;
        check_reg(1, 16'h1234);

        step("4. Two different registers read at the same time");
        ReadReg1 = 1; ReadReg2 = 7; #1;     // two different registers at once
        if (ReadData1 !== 16'h1234 || ReadData2 !== 16'hBEEF) begin
            $display("   port1 R1 = %h, port2 R7 = %h   FAIL", ReadData1, ReadData2);
            errors = errors + 1;
        end
        else if ($test$plusargs("v"))
            $display("   port1 R1 = %h   port2 R7 = %h   (expected 1234, beef)   PASS",
                     ReadData1, ReadData2);

        step("5. Reset again clears everything");
        resetn = 0; #1; resetn = 1;         // reset clears everything
        check_reg(1, 0);
        check_reg(7, 0);

        if ($test$plusargs("v")) $display("");
        if (errors == 0)
            $display("REGFILE TEST PASSED");
        else
            $display("REGFILE TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule




