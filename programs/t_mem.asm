

; t_mem.asm - LW / SW with positive and negative offsets, array sum

.org 0x000
.word 0x0400              ; stack pointer start

.org 0x020
    LI   R1, arr          ; R1 = address of the array
    LW   R2, 0(R1)        ; first element (10)
    LW   R3, 4(R1)        ; last element (25)
    LI   R4, arr_end      ; one past the end
    LW   R5, -1(R4)       ; negative offset: last element again

    ADDI R6, R0, 0        ; sum = 0
    ADDI R7, R0, 5        ; count = 5
loop:
    BEQ  R7, R0, done
    LW   R3, 0(R1)
    ADD  R6, R6, R3       ; sum = sum + arr[i]
    ADDI R1, R1, 1
    ADDI R7, R7, -1
    B    loop
done:
    SW   R6, 0(R4)        ; store sum just after the array
    SW   R6, 31(R4)       ; largest positive offset
    SW   R6, -32(R4)      ; most negative offset
    HALT

.org 0x200
arr:
.word 10, -3, 7, 0x100, 25
arr_end:

