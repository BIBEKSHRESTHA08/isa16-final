
; c_compare.asm - all six C comparisons, each turned into 0 / 1
;   void cmp6(int a, int b, int *r) {
;     r[0] = (a == b); r[1] = (a != b); r[2] = (a <  b);
;     r[3] = (a <= b); r[4] = (a >  b); r[5] = (a >= b); }
;   cmp6(-5, 3, r1);  cmp6(3, 3, r2);  cmp6(3, -5, r3);

.org 0x000
.word 0x0400              ; stack pointer start

.org 0x020
    LW   R6, 0(R0)        ; sp

    LI   R1, -5           ; a < b case
    LI   R2, 3
    LI   R3, r1
    CALL cmp6

    LI   R1, 3            ; a == b case
    LI   R3, r2
    CALL cmp6

    LI   R2, -5           ; a > b case
    LI   R3, r3
    CALL cmp6

    HALT

; cmp6: a in R1, b in R2, address of r in R3
cmp6:
    ADDI R5, R0, 1        ; R5 = 1 (true)

    SW   R0, 0(R3)        ; ==  : 0 unless equal
    BEQ  R1, R2, eq_t
    B    ne
eq_t:
    SW   R5, 0(R3)

ne:
    SW   R5, 1(R3)        ; !=  : 1 unless equal
    BEQ  R1, R2, ne_f
    B    lt
ne_f:
    SW   R0, 1(R3)

lt:
    SLT  R4, R1, R2       ; <   : a < b
    SW   R4, 2(R3)
    SUB  R4, R5, R4       ; >=  : 1 - (a < b)
    SW   R4, 5(R3)

    SLT  R4, R2, R1       ; >   : b < a
    SW   R4, 4(R3)
    SUB  R4, R5, R4       ; <=  : 1 - (b < a)
    SW   R4, 3(R3)

    RET

.org 0x200
r1:
    .word 0, 0, 0, 0, 0, 0    ; results for (-5, 3)
r2:
    .word 0, 0, 0, 0, 0, 0    ; results for ( 3, 3)
r3:
    .word 0, 0, 0, 0, 0, 0    ; results for ( 3,-5)
    
    
