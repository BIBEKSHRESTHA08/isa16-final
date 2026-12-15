// registers



module regfile (
    input  logic        clk,
    input  logic        resetn,                  // active low
    input  logic        RegWrite,
    input  logic [2:0]  ReadReg1, ReadReg2, WriteReg,
    input  logic [15:0] WriteData,
    output logic [15:0] ReadData1, ReadData2
);

    logic [15:0] regs [0:7];

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            for (int i = 0; i < 8; i++)
                regs[i] <= 16'd0;
        end
        else if (RegWrite && WriteReg != 3'd0)   // R0 is never written
            regs[WriteReg] <= WriteData;
    end

    assign ReadData1 = (ReadReg1 == 3'd0) ? 16'd0 : regs[ReadReg1];
    assign ReadData2 = (ReadReg2 == 3'd0) ? 16'd0 : regs[ReadReg2];

endmodule
