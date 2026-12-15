


; smoke.asm - ISA16 smoke test (LDI, ADDI, ADD, SW, LW, BEQ loop, MUL)

.org 0x000                ; constant pool (data memory)
.word 0x0400              ; starting stack pointer
.word 0x8000              ; float sign mask

.org 0x020                ; program starts here
    LDI  R1, 0x12
    LDI  R1, 0x34         ; R1 = 0x1234
    ADDI R2, R0, 5        ; R2 = 5 (loop counter)
    ADD  R3, R1, R2       ; R3 = 0x1239

    LDI  R4, 0x02
    LDI  R4, 0x00         ; R4 = 0x0200 (data address)
    SW   R3, 0(R4)        ; mem[0x200] = 0x1239
    LW   R5, 0(R4)        ; R5 = 0x1239

    ADDI R6, R0, 0        ; R6 = 0

loop:
    BEQ  R2, R0, done     ; leave when R2 == 0
    ADDI R6, R6, 3        ; R6 = R6 + 3
    ADDI R2, R2, -1       ; R2 = R2 - 1
    BEQ  R0, R0, loop     ; always jump back

done:
    MUL  R7, R6, R6       ; R7 = 15 * 15 = 225
    HALT
