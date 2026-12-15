

; t_ldi.asm - LDI and LI test

.org 0x020
    LDI  R1, 0xAB         ; R1 = 0x00AB
    LDI  R1, 0xCD         ; R1 = 0xABCD
    LDI  R1, 0xEF         ; R1 = 0xCDEF (old high byte pushed out)

    LI   R2, 31           ; fits in ADDI (largest)
    LI   R3, -32          ; fits in ADDI (smallest)
    LI   R4, 32           ; too big, so two LDIs
    LI   R5, 0x8000
    LI   R6, 0xFFFF
    LI   R7, -1           ; fits in ADDI, gives 0xFFFF

    HALT
    
