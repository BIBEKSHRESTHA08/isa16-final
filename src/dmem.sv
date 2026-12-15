// data memory


module dmem (
    input  logic clk,
    input  logic MemRead,             // LW
    input  logic MemWrite,            // SW
    input  logic [9:0] addr,          // from ALU result
    input  logic [15:0] WriteData,
    output logic [15:0] ReadData
);

    logic [15:0] mem [0:1023];        // 1024 words x 16 bits
    integer i;

    // start with all zeros, then load constants and data
    initial begin
        for (i = 0; i < 1024; i = i + 1)
            mem[i] = 16'd0;

        $readmemh("programs/prog_dmem.hex", mem);
    end

    // write on the clock edge (plain always, since mem is also set in initial)
    always @(posedge clk)
        if (MemWrite)
            mem[addr] <= WriteData;

    // read only when MemRead = 1
    assign ReadData = MemRead ? mem[addr] : 16'd0;

endmodule

