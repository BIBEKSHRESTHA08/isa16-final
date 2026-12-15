//


//	cpu_testbench

module cpu_tb;

    logic clk = 0;
    logic resetn;
    logic [9:0] PC;
    logic Halt;

    integer cycles = 0;
    integer errors = 0;
    integer checks = 0;
    integer fd, n;

    string expfile, line, key;
    logic [15:0] a, v;
    logic [9:0] halt_pc;

    isa16_top dut (
        .clk(clk),
        .resetn(resetn),
        .UseSwitch(1'b0),           // simulation: instructions come from memory
        .SwitchInstr(16'h0000),
        .PC(PC),
        .Halt(Halt),
        .Instr(),                   // display outputs are only used on the FPGA
        .Result(),
        .RegWrite()
    );

    always #5 clk = ~clk;


    function string dis(input [15:0] i);
        string names [16] = '{"ADD","SUB","MUL","AND","OR","SLT","ADDI","LW",
                              "SW","BEQ","LDI","JAL","JR","FADD","FMUL","HALT"};
        logic [3:0] op;
        op = i[15:12];
        case (op)
            4'h6:       return $sformatf("ADDI R%0d, R%0d, %0d", i[11:9], i[8:6], $signed(i[5:0]));
            4'h7, 4'h8: return $sformatf("%s R%0d, %0d(R%0d)", names[op], i[11:9], $signed(i[5:0]), i[8:6]);
            4'h9:       return $sformatf("BEQ R%0d, R%0d, %0d", i[11:9], i[8:6], $signed(i[5:0]));
            4'hA:       return $sformatf("LDI R%0d, 0x%h", i[11:9], i[7:0]);
            4'hB:       return $sformatf("JAL 0x%h", i[9:0]);
            4'hC:       return $sformatf("JR R%0d", i[8:6]);
            4'hF:       return "HALT";
            default:    return $sformatf("%s R%0d, R%0d, R%0d", names[op], i[11:9], i[8:6], i[5:3]);
        endcase
    endfunction


    task trace;
        string effect;
        effect = "";
        if (dut.RegWrite && dut.WriteReg != 0)
            effect = $sformatf("R%0d <- %h", dut.WriteReg, dut.Result);
        else if (dut.RegWrite)
            effect = "write to R0 ignored";
        if (dut.MemWrite)
            effect = $sformatf("mem[%h] <- %h", dut.ALUResult[9:0], dut.ReadData2);
        if (dut.NextPC != dut.PCPlus1 && !Halt)
            effect = {effect, (effect == "") ? "" : "   ", $sformatf("(next PC %h)", dut.NextPC)};
        $display("%4d  %h  %h  %-20s %s", cycles, PC, dut.Instr, dis(dut.Instr), effect);
    endtask

    initial begin
        
        if (!$value$plusargs("EXP=%s", expfile)) begin
            $display("Usage: ./cpu.simv +EXP=programs/smoke.exp");
            $finish;
        end

        resetn = 0;
        #12;
        resetn = 1;

        if ($test$plusargs("v")) begin
            $display("                     Program trace                ");
            $display(" cyc  PC   code  instruction          effect");
        end

        // run until HALT (give up after 10000 cycles)
        while (!Halt && cycles < 10000) begin
            if ($test$plusargs("v")) trace;
            @(posedge clk);
            #1;
            cycles++;
        end

        if (!Halt) begin
            $display("FAIL: Processor did not halt");
            errors++;
        end
        else begin
            if ($test$plusargs("v")) trace;      // the HALT line
            // cycles = instructions before HALT (HALT itself is 1 more cycle)
            $display("HALT at PC=%h after %0d cycles", PC, cycles);

            // HALT must keep the processor stopped: run 5 more cycles
            halt_pc = PC;
            repeat (5) @(posedge clk);
            #1;

            checks++;
            if (PC !== halt_pc) begin
                $display("FAIL: PC moved after HALT (%h -> %h)",
                         halt_pc, PC);
                errors++;
            end
            else if ($test$plusargs("v"))
                $display("PC still %h after 5 more cycles          PASS", PC);
        end

        fd = $fopen(expfile, "r");

        if (fd == 0) begin
            $display("Cannot open %s", expfile);
            $finish;
        end

        if ($test$plusargs("v")) begin
            $display("");
            $display("         Checks from %s         ", expfile);
        end

        
        while (!$feof(fd)) begin
            n = $fgets(line, fd);
            n = $sscanf(line, "%s %h %h", key, a, v);

            if (key == "reg" && n == 3) begin
                checks++;
                if (dut.rf.regs[a] !== v) begin
                    $display("FAIL: R%0d = %h, expected %h",
                             a, dut.rf.regs[a], v);
                    errors++;
                end
                else if ($test$plusargs("v"))
                    $display("reg R%0d      expected %h   got %h   PASS", a, v, dut.rf.regs[a]);
            end

            else if (key == "mem" && n == 3) begin
                checks++;
                if (dut.dm.mem[a[9:0]] !== v) begin
                    $display("FAIL: mem[%h] = %h, expected %h",
                             a[9:0], dut.dm.mem[a[9:0]], v);
                    errors++;
                end
                else if ($test$plusargs("v"))
                    $display("mem[%h]    expected %h   got %h   PASS", a[9:0], v, dut.dm.mem[a[9:0]]);
            end

            else if (key == "pc" && n >= 2) begin      // pc line has only 2 values
                checks++;
                if (PC !== a[9:0]) begin
                    $display("FAIL: PC = %h, expected %h", PC, a[9:0]);
                    errors++;
                end
                else if ($test$plusargs("v"))
                    $display("PC          expected %h    got %h    PASS", a[9:0], PC);
            end
        end

        $fclose(fd);

        if (errors == 0)
            $display("PASS: %0d checks", checks);
        else
            $display("FAIL: %0d errors in %0d checks", errors, checks);

        $finish;
    end

endmodule




