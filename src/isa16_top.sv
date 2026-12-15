
// top level combining all


module isa16_top (
    input  logic clk,
    input  logic resetn,          // active low
    input  logic UseSwitch,       // 1 = instruction from switches (FPGA)
    input  logic [15:0] SwitchInstr,
    output logic [9:0] PC,
    output logic Halt,
    output logic [15:0] Instr,    // shown on HEX on the board
    output logic [15:0] Result,   // shown on HEX on the board
    output logic RegWrite         // board updates the display when this is 1
);

    // Instruction fields (same bit positions in every format)
    logic [15:0] MemInstr;        // instruction from memory
    logic [3:0] opcode;
    logic [2:0] rd, rs, rt;
    logic [5:0] imm6;
    logic [7:0] imm8;
    logic [9:0] addr10;

    assign opcode = Instr[15:12];
    assign rd     = Instr[11:9];   // rd or rA
    assign rs     = Instr[8:6];    // rs or rB
    assign rt     = Instr[5:3];
    assign imm6   = Instr[5:0];
    assign imm8   = Instr[7:0];
    assign addr10 = Instr[9:0];

    // Control signals
    logic ALUSrc, MemRead, MemWrite;
    logic Read2Sel, WriteR7;
    logic Branch, Jump, JumpReg, FPUOp;
    logic [2:0] ALUControl, ResultSrc;

    // Datapath signals
    logic [2:0] ReadReg2, WriteReg;
    logic [15:0] ReadData1, ReadData2;
    logic [15:0] SignImm, ALUB, ALUResult;
    logic [15:0] MemData, FPUResult;
    logic [15:0] LDIValue;
    logic [9:0] PCPlus1, BranchTarget, NextPC;
    logic Zero;

    // Program counter
    assign PCPlus1 = PC + 10'd1;            // word addressed, so +1

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn)
            PC <= 10'h020;                  // programs start at 0x020
        else if (!Halt)                     // HALT: PC stays on HALT
            PC <= NextPC;
    end

    // Instruction fetch
    imem im (
        .addr(PC),
        .instr(MemInstr)
    );

    // pick switches or memory
    assign Instr = UseSwitch ? SwitchInstr : MemInstr;

    // Control unit
    control ctrl (
        .opcode(opcode),
        .RegWrite(RegWrite),
        .ALUSrc(ALUSrc),
        .ALUControl(ALUControl),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ResultSrc(ResultSrc),
        .Read2Sel(Read2Sel),
        .WriteR7(WriteR7),
        .Branch(Branch),
        .Jump(Jump),
        .JumpReg(JumpReg),
        .FPUOp(FPUOp),
        .Halt(Halt)
    );

    // Register file
    assign ReadReg2 = Read2Sel ? rd : rt;   // SW, BEQ, LDI read rA
    assign WriteReg = WriteR7 ? 3'd7 : rd;  // JAL writes R7

    regfile rf (
        .clk(clk),
        .resetn(resetn),
        .RegWrite(RegWrite),
        .ReadReg1(rs),
        .ReadReg2(ReadReg2),
        .WriteReg(WriteReg),
        .WriteData(Result),
        .ReadData1(ReadData1),
        .ReadData2(ReadData2)
    );

    // ALU
    assign SignImm = {{10{imm6[5]}}, imm6};      // sign extend imm6 to 16 bits
    assign ALUB = ALUSrc ? SignImm : ReadData2;

    alu alu_unit (
        .A(ReadData1),
        .B(ALUB),
        .ALUControl(ALUControl),
        .Result(ALUResult),
        .Zero(Zero)
    );

    // Floating point unit
    fpu fpu_unit (
        .a(ReadData1),
        .b(ReadData2),
        .FPUOp(FPUOp),
        .y(FPUResult)
    );

    // LDI: rd = (rd << 8) | imm8
    assign LDIValue = {ReadData2[7:0], imm8};

    // Data memory (address comes from the ALU)
    dmem dm (
        .clk(clk),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .addr(ALUResult[9:0]),
        .WriteData(ReadData2),
        .ReadData(MemData)
    );

    // Value written into a register
    always_comb begin
        case (ResultSrc)
            3'd0: Result = ALUResult;
            3'd1: Result = MemData;            // LW
            3'd2: Result = FPUResult;          // FADD, FMUL
            3'd3: Result = {6'b0, PCPlus1};    // JAL return address
            3'd4: Result = LDIValue;           // LDI
            default: Result = 16'd0;
        endcase
    end

    // Next instruction address
    assign BranchTarget = PCPlus1 + SignImm[9:0];

    always_comb begin
        if (JumpReg)
            NextPC = ReadData1[9:0];           // JR
        else if (Jump)
            NextPC = addr10;                   // JAL
        else if (Branch && Zero)
            NextPC = BranchTarget;             // BEQ taken
        else
            NextPC = PCPlus1;
    end

endmodule





