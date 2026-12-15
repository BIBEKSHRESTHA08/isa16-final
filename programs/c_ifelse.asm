

; c_ifelse.asm - if-else
;   int a = 5, b = 9;
;   if (a > b) max = a; else max = b;     // max = 9
;   if (a == 5) x = 1;  else x = 2;       // x = 1

.org 0x020
    LI   R5, a            ; R5 = address of the variables
    LW   R1, 0(R5)        ; a
    LW   R2, 1(R5)        ; b

    SLT  R3, R2, R1       ; a > b  is  b < a
    BEQ  R3, R0, else1    ; false -> else
    SW   R1, 2(R5)        ; max = a
    B    end1

else1:
    SW   R2, 2(R5)        ; max = b

end1:
    ADDI R4, R0, 5
    BEQ  R1, R4, then2    ; a == 5 -> then
    ADDI R6, R0, 2        ; x = 2
    B    end2

then2:
    ADDI R6, R0, 1        ; x = 1

end2:
    SW   R6, 3(R5)
    HALT

.org 0x200
a:
    .word 5, 9            ; a, b
    .word 0, 0            ; max, x
    
    
