//
// control unit testbench


//



module control_tb;

    logic [3:0] opcode;
    logic RegWrite, ALUSrc, MemRead, MemWrite;
    logic Read2Sel, WriteR7, Branch, Jump, JumpReg;
    logic FPUOp, Halt;
    logic [2:0] ALUControl, ResultSrc;

    integer errors = 0;
    string names [16] = '{"ADD","SUB","MUL","AND","OR","SLT","ADDI","LW",
                          "SW","BEQ","LDI","JAL","JR","FADD","FMUL","HALT"};

    control dut(.opcode(opcode), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
                .ALUControl(ALUControl), .MemRead(MemRead), .MemWrite(MemWrite),
                .ResultSrc(ResultSrc), .Read2Sel(Read2Sel), .WriteR7(WriteR7),
                .Branch(Branch), .Jump(Jump), .JumpReg(JumpReg),
                .FPUOp(FPUOp), .Halt(Halt));

    task check(input [3:0] op);
        integer bad;
        begin
            opcode = op;
            #1;
            bad = 0;

            case (op)
                4'h0: if (!RegWrite || ALUControl != 0) bad = 1;                        // ADD
                4'h1: if (!RegWrite || ALUControl != 1) bad = 1;                        // SUB
                4'h2: if (!RegWrite || ALUControl != 5) bad = 1;                        // MUL
                4'h3: if (!RegWrite || ALUControl != 2) bad = 1;                        // AND
                4'h4: if (!RegWrite || ALUControl != 3) bad = 1;                        // OR
                4'h5: if (!RegWrite || ALUControl != 4) bad = 1;                        // SLT
                4'h6: if (!RegWrite || !ALUSrc) bad = 1;                                // ADDI
                4'h7: if (!RegWrite || !ALUSrc || !MemRead || ResultSrc != 1) bad = 1;  // LW
                4'h8: if (RegWrite || !ALUSrc || !MemWrite || !Read2Sel) bad = 1;       // SW
                4'h9: if (RegWrite || !Branch || !Read2Sel || ALUControl != 1) bad = 1; // BEQ
                4'hA: if (!RegWrite || !Read2Sel || ResultSrc != 4) bad = 1;            // LDI
                4'hB: if (!RegWrite || !Jump || !WriteR7 || ResultSrc != 3) bad = 1;    // JAL
                4'hC: if (RegWrite || !JumpReg) bad = 1;                                // JR
                4'hD: if (!RegWrite || ResultSrc != 2 || FPUOp != 0) bad = 1;           // FADD
                4'hE: if (!RegWrite || ResultSrc != 2 || FPUOp != 1) bad = 1;           // FMUL
                4'hF: if (RegWrite || !Halt) bad = 1;                                   // HALT
            endcase

            if (op != 4'h8 && MemWrite)   // only SW may write memory
                bad = 1;

            if (bad)
                errors = errors + 1;

            // print one row (always on FAIL, with +v on PASS)
            if (bad || $test$plusargs("v"))
                $display("%b  %-4s    %b     %b     %b     %b     %b     %0d     %b     %b     %b     %b     %b     %b     %b    %s",
                         op, names[op], RegWrite, ALUSrc, ALUControl, MemRead, MemWrite,
                         ResultSrc, Read2Sel, WriteR7, Branch, Jump, JumpReg, FPUOp, Halt,
                         bad ? "FAIL" : "PASS");
        end
    endtask

    initial begin
        if ($test$plusargs("v")) begin
            $display("              Control unit test               ");
            $display("op    name  RegWr ALUSrc ALUCtl MemRd MemWr ResSrc Rd2Sel WrR7 Branch Jump JmpReg FPUOp Halt");
        end

        for (integer i = 0; i < 16; i = i + 1)
            check(i);

        if ($test$plusargs("v")) $display("");
        if (errors == 0)
            $display("CONTROL TEST PASSED");
        else
            $display("CONTROL TEST FAILED: %0d errors", errors);

        $finish;
    end

endmodule



