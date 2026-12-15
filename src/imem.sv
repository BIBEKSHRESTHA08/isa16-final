// instruction memory

module imem (
    input  logic [9:0] addr,          // from PC
    output logic [15:0] instr
);

    logic [15:0] mem [0:1023];        // 1024 words x 16 bits

    // load the program made by the assembler
    initial
        $readmemh("programs/prog_imem.hex", mem);

    assign instr = mem[addr];

endmodule


