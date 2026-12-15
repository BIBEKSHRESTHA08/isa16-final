

; c_arith.asm - assignment with + - * & |
;   int a = 7, b = 5, c = 3, d = 2;
;   x = a + b - c * d;      // 6
;   y = a & b;              // 5
;   z = a | b;              // 7
;   w = c - a;              // -4

.org 0x020
    LI   R5, a            ; R5 = address of the variables
    LW   R1, 0(R5)        ; a
    LW   R2, 1(R5)        ; b
    LW   R3, 2(R5)        ; c
    LW   R4, 3(R5)        ; d

    ADD  R6, R1, R2       ; a + b
    MUL  R7, R3, R4       ; c * d
    SUB  R6, R6, R7       ; x
    SW   R6, 4(R5)

    AND  R6, R1, R2       ; y
    SW   R6, 5(R5)

    OR   R6, R1, R2       ; z
    SW   R6, 6(R5)

    SUB  R6, R3, R1       ; w
    SW   R6, 7(R5)

    HALT

.org 0x200
a:
    .word 7, 5, 3, 2      ; a, b, c, d
    .word 0, 0, 0, 0      ; x, y, z, w
    
    
