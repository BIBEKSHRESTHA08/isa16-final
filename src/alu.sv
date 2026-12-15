// alu

module alu (
    input  logic [15:0] A,
    input  logic [15:0] B,
    input  logic [2:0]  ALUControl,
    output logic [15:0] Result,
    output logic        Zero        // 1 when Result is 0, used by BEQ
);

    always_comb begin
        case (ALUControl)
            3'b000:  Result = A + B;                                      // ADD, ADDI, LW/SW address
            3'b001:  Result = A - B;                                      // SUB, BEQ
            3'b010:  Result = A & B;                                      // AND
            3'b011:  Result = A | B;                                      // OR
            3'b100:  Result = ($signed(A) < $signed(B)) ? 16'd1 : 16'd0;  // SLT (signed)
            3'b101:  Result = A * B;                                      // MUL, low 16 bits
            default: Result = 16'd0;
        endcase
    end

    assign Zero = (Result == 16'd0);

endmodule
