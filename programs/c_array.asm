

; c_array.asm - one-dimensional integer array
;   int a[5] = {10, 20, 30, 40, 50};
;   int i = 2;
;   a[4] = a[0] + a[1];     // 30
;   a[i] = a[i] * 3;        // 90
;   x = a[i + 1];           // 40

.org 0x020
    LI   R1, a            ; R1 = address of a[0]
    ADDI R2, R0, 2        ; i = 2

    LW   R3, 0(R1)        ; a[0]
    LW   R4, 1(R1)        ; a[1]
    ADD  R3, R3, R4
    SW   R3, 4(R1)        ; a[4]

    ADD  R5, R1, R2       ; address of a[i] = a + i
    LW   R3, 0(R5)
    ADDI R4, R0, 3
    MUL  R3, R3, R4
    SW   R3, 0(R5)        ; a[i] = a[i] * 3

    LW   R6, 1(R5)        ; x = a[i + 1]
    SW   R6, 5(R1)

    HALT

.org 0x200
a:
    .word 10, 20, 30, 40, 50   ; a[0..4]
    .word 0                    ; x
    
    
    
