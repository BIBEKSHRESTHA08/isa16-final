

; f_arith.asm - FADD, FMUL, float subtract and float compare
;   float a = 1.5, b = 2.25;
;   s = a + b;  p = a * b;  d = a - b;  lt = (a < b);  gt = (b < a);

.org 0x000
.word 0x0400              ; stack pointer start
.word 0x8000              ; float sign mask

.org 0x020
    LI   R5, 0x0200       ; R5 = address of the data
    LW   R1, 0(R5)        ; a = 1.5
    LW   R2, 1(R5)        ; b = 2.25
    LW   R6, 1(R0)        ; R6 = 0x8000 (sign mask)

    FADD R3, R1, R2       ; s = a + b = 3.75
    SW   R3, 2(R5)
    FMUL R3, R1, R2       ; p = a * b = 3.375
    SW   R3, 3(R5)

    ADD  R4, R2, R6       ; -b (flip the sign bit)
    FADD R3, R1, R4       ; d = a + (-b) = -0.75
    SW   R3, 4(R5)

    SLT  R3, R3, R0       ; a < b  <=>  (a - b) is negative
    SW   R3, 5(R5)

    ADD  R4, R1, R6       ; -a
    FADD R3, R2, R4       ; b - a = 0.75
    SLT  R3, R3, R0       ; b < a ?
    SW   R3, 6(R5)
    HALT

.org 0x200
.float16 1.5, 2.25        ; a, b
.word 0, 0, 0, 0, 0       ; s, p, d, lt, gt


