
; t_alu.asm - tests ADD, SUB, AND, OR, SLT (with overflow cases), NEG, MOV, MUL overflow
; results are stored at 0x200..0x20A

.org 0x020
    LI   R1, 0x7FFF       ; largest positive number
    LI   R2, 1
    ADD  R3, R1, R2       ; 0x8000 (wraps around)
    SUB  R4, R2, R1       ; 1 - 32767 = 0x8002

    LI   R5, 0x0200       ; address for results
    SW   R3, 0(R5)
    SW   R4, 1(R5)

    LI   R1, 0xF0F0
    LI   R2, 0x0FF0
    AND  R3, R1, R2       ; 0x00F0
    OR   R4, R1, R2       ; 0xFFF0
    SW   R3, 2(R5)
    SW   R4, 3(R5)

    LI   R1, 0x8000       ; -32768
    LI   R2, 1
    SLT  R3, R1, R2       ; -32768 < 1 -> 1 (overflow case)
    SLT  R4, R2, R1       ; 1 < -32768 -> 0
    SW   R3, 4(R5)
    SW   R4, 5(R5)

    LI   R1, 0x7FFF
    SLT  R3, R1, R5       ; 32767 < 512 -> 0
    SLT  R4, R5, R1       ; 512 < 32767 -> 1
    SW   R3, 6(R5)
    SW   R4, 7(R5)

    SLT  R3, R5, R5       ; equal -> 0
    NEG  R4, R5           ; -512 = 0xFE00
    MOV  R6, R4           ; copy
    SW   R3, 8(R5)
    SW   R4, 9(R5)

    LI   R1, 300
    MUL  R3, R1, R1       ; 90000 = 0x15F90, keeps low 16 bits
    SW   R3, 10(R5)

    HALT
    
    
