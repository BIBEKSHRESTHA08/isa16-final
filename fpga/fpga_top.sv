

// DE2-115 top: switches give the instruction, KEY1 is the clock, HEX shows the output

module fpga_top (
    input  logic [17:0] SW,
    input  logic [3:0]  KEY,          // keys are active low (pressed = 0)
    output logic [17:0] LEDR,
    output logic [6:0]  HEX0, HEX1, HEX2, HEX3,
    output logic [6:0]  HEX4, HEX5, HEX6, HEX7
);

    logic clk, resetn;
    logic [9:0]  PC;
    logic Halt, RegWrite;
    logic [15:0] Instr, Result;
    logic [15:0] Shown;               // value kept on HEX3-0

    assign clk    = ~KEY[1];          // press KEY1 = one clock edge
    assign resetn = KEY[0];           // press KEY0 = reset

    isa16_top cpu (
        .clk(clk),
        .resetn(resetn),
        .UseSwitch(~SW[17]),          // SW17 down = switch mode
        .SwitchInstr(SW[15:0]),
        .PC(PC),
        .Halt(Halt),
        .Instr(Instr),
        .Result(Result),
        .RegWrite(RegWrite)
    );

    // keep the last value written to a register
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn)
            Shown <= 16'd0;
        else if (RegWrite)
            Shown <= Result;
    end

    // LEDs
    assign LEDR[9:0]   = PC;
    assign LEDR[16:10] = 7'd0;
    assign LEDR[17]    = Halt;

    // HEX7-4 = instruction, HEX3-0 = result
    seven_seg h7 (.digit(Instr[15:12]), .seg(HEX7));
    seven_seg h6 (.digit(Instr[11:8]),  .seg(HEX6));
    seven_seg h5 (.digit(Instr[7:4]),   .seg(HEX5));
    seven_seg h4 (.digit(Instr[3:0]),   .seg(HEX4));
    seven_seg h3 (.digit(Shown[15:12]), .seg(HEX3));
    seven_seg h2 (.digit(Shown[11:8]),  .seg(HEX2));
    seven_seg h1 (.digit(Shown[7:4]),   .seg(HEX1));
    seven_seg h0 (.digit(Shown[3:0]),   .seg(HEX0));

endmodule

