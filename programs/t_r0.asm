
; t_r0.asm - R0 test: R0 always reads 0, writes are ignored

.org 0x020
    LI   R1, 0x1234
    ADD  R0, R1, R1       ; try to write R0 (ADD)
    ADDI R0, R0, 7        ; try again (ADDI)
    LDI  R0, 0x55         ; try again (LDI)
    LW   R0, 0(R0)        ; try again (LW)

    ADD  R2, R0, R0       ; R2 = 0 only if R0 stayed 0
    ADDI R3, R0, 5        ; R3 = 5 only if R0 stayed 0

    HALT
    
    
