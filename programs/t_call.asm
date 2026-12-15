

; t_call.asm - CALL / RET, nested call, stack with PUSH / POP

.org 0x000
.word 0x0400              ; stack pointer start

.org 0x020
    LW   R6, 0(R0)        ; R6 = sp = 0x400
    LI   R1, 3
    CALL square_plus1     ; R1 = 3*3 + 1 = 10
    MOV  R4, R1
    LI   R1, 6
    CALL square_plus1     ; R1 = 6*6 + 1 = 37
    ADD  R5, R4, R1       ; 10 + 37 = 47
    HALT

square_plus1:             ; R1 = R1*R1 + 1
    PUSH R7               ; save return address (inc will overwrite R7)
    MUL  R1, R1, R1
    CALL inc
    POP  R7
    RET

inc:
    ADDI R1, R1, 1
    RET
    
    
