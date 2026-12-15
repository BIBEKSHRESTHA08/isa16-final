
// control unit

module control (
    input  logic [3:0] opcode,
    output logic RegWrite,
    output logic ALUSrc,              // 0 = register, 1 = immediate
    output logic [2:0] ALUControl,
    output logic MemRead,
    output logic MemWrite,
    output logic [2:0] ResultSrc,     // 0 ALU, 1 memory, 2 FPU, 3 PC+1, 4 LDI
    output logic Read2Sel,            // 0 = rt, 1 = rA
    output logic WriteR7,
    output logic Branch,
    output logic Jump,
    output logic JumpReg,
    output logic FPUOp,               // 0 = FADD, 1 = FMUL
    output logic Halt
);

    always_comb begin

        RegWrite = 0;
        ALUSrc = 0;
        ALUControl = 3'b000;
        MemRead = 0;
        MemWrite = 0;
        ResultSrc = 3'd0;
        Read2Sel = 0;
        WriteR7 = 0;
        Branch = 0;
        Jump = 0;
        JumpReg = 0;
        FPUOp = 0;
        Halt = 0;

        case (opcode)

            4'h0: begin RegWrite = 1; ALUControl = 3'b000; end   // ADD
            4'h1: begin RegWrite = 1; ALUControl = 3'b001; end   // SUB
            4'h2: begin RegWrite = 1; ALUControl = 3'b101; end   // MUL
            4'h3: begin RegWrite = 1; ALUControl = 3'b010; end   // AND
            4'h4: begin RegWrite = 1; ALUControl = 3'b011; end   // OR
            4'h5: begin RegWrite = 1; ALUControl = 3'b100; end   // SLT

            4'h6: begin RegWrite = 1; ALUSrc = 1; end            // ADDI

            4'h7: begin                                          // LW
                RegWrite = 1;
                ALUSrc = 1;
                MemRead = 1;
                ResultSrc = 3'd1;
            end

            4'h8: begin                                          // SW
                ALUSrc = 1;
                MemWrite = 1;
                Read2Sel = 1;
            end

            4'h9: begin                                          // BEQ
                ALUControl = 3'b001;
                Branch = 1;
                Read2Sel = 1;
            end

            4'hA: begin                                          // LDI
                RegWrite = 1;
                Read2Sel = 1;
                ResultSrc = 3'd4;
            end

            4'hB: begin                                          // JAL
                RegWrite = 1;
                WriteR7 = 1;
                ResultSrc = 3'd3;
                Jump = 1;
            end

            4'hC: JumpReg = 1;                                   // JR

            4'hD: begin                                          // FADD
                RegWrite = 1;
                ResultSrc = 3'd2;
                FPUOp = 0;
            end

            4'hE: begin                                          // FMUL
                RegWrite = 1;
                ResultSrc = 3'd2;
                FPUOp = 1;
            end

            4'hF: Halt = 1;                                      // HALT

        endcase
    end

endmodule



