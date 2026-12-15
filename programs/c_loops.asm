

; c_loops.asm - while loop and for loop
;   int i = 1, sum = 0;
;   while (i <= 5) { sum = sum + i; i = i + 1; }    // sum = 15
;   int prod = 1;
;   for (int j = 0; j < 4; j++) prod = prod * 3;    // prod = 81

.org 0x020
    ADDI R1, R0, 1        ; i = 1
    ADDI R2, R0, 0        ; sum = 0
    ADDI R3, R0, 5        ; n = 5

while:
    SLT  R4, R3, R1       ; i <= n  is  not (n < i)
    BEQ  R4, R0, body1    ; true -> body
    B    done1

body1:
    ADD  R2, R2, R1       ; sum = sum + i
    ADDI R1, R1, 1        ; i = i + 1
    B    while

done1:
    ADDI R5, R0, 1        ; prod = 1
    ADDI R6, R0, 0        ; j = 0
    ADDI R3, R0, 4        ; n = 4
    ADDI R7, R0, 3

for:
    SLT  R4, R6, R3       ; j < n
    BEQ  R4, R0, done2    ; false -> leave the loop
    MUL  R5, R5, R7       ; prod = prod * 3
    ADDI R6, R6, 1        ; j++
    B    for

done2:
    LI   R4, 0x0200
    SW   R2, 0(R4)        ; save sum
    SW   R5, 1(R4)        ; save prod
    HALT
    
    
