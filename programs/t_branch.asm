

; t_branch.asm - BEQ taken / not taken, forward, long jump with LW + JR

.org 0x000
.word 0x0400
.word far                 ; word 1 = address of "far"

.org 0x020
    ADDI R1, R0, 0        ; R1 collects marks
    ADDI R2, R0, 2
    BEQ  R2, R0, bad      ; not taken (2 != 0)
    ADDI R1, R1, 1        ; +1
    BEQ  R2, R2, fwd      ; taken forward
bad:
    ADDI R1, R1, 30       ; must be skipped
fwd:
    ADDI R1, R1, 2        ; +2
    LW   R3, 1(R0)        ; R3 = address of far
    JR   R3               ; long jump (too far for BEQ)
back:
    ADDI R1, R1, 8        ; +8
    HALT

.org 0x180
far:
    ADDI R1, R1, 4        ; +4
    LI   R4, back
    JR   R4               ; jump back
    
    
