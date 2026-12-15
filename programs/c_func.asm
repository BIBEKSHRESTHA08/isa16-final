

; c_func.asm - functions: pass by value, pass by reference, recursion
;   int add3(int x, int y, int z) { return x + y + z; }        // by value
;   void swap(int *p, int *q) { int t = *p; *p = *q; *q = t; }  // by reference
;   int fact(int n) { if (n == 0) return 1; return n * fact(n - 1); }
;   int u = 11, v = 22;
;   s = add3(u, v, 5);  swap(&u, &v);  f = fact(6);

.org 0x000
.word 0x0400              ; stack pointer start

.org 0x020
    LW   R6, 0(R0)        ; sp = 0x400

    LI   R4, vars
    LW   R1, 0(R4)        ; x = u  (copy of the value)
    LW   R2, 1(R4)        ; y = v
    ADDI R3, R0, 5        ; z = 5
    CALL add3
    SW   R1, 2(R4)        ; s = 38

    ADDI R1, R4, 0        ; p = &u  (address, not value)
    ADDI R2, R4, 1        ; q = &v
    CALL swap             ; u = 22, v = 11

    ADDI R1, R0, 6
    CALL fact
    SW   R1, 3(R4)        ; f = 720

    HALT

add3:                     ; return x + y + z in R1
    ADD  R1, R1, R2
    ADD  R1, R1, R3
    RET

swap:                     ; works on memory through the addresses
    LW   R3, 0(R1)        ; t  = *p
    LW   R5, 0(R2)
    SW   R5, 0(R1)        ; *p = *q
    SW   R3, 0(R2)        ; *q = t
    RET

fact:
    BEQ  R1, R0, base     ; if (n == 0) return 1
    PUSH R7               ; save return address
    PUSH R1               ; save n
    ADDI R1, R1, -1
    CALL fact             ; R1 = fact(n - 1)
    POP  R2               ; R2 = n
    POP  R7
    MUL  R1, R2, R1       ; return n * fact(n - 1)
    RET

base:
    ADDI R1, R0, 1
    RET

.org 0x200
vars:
    .word 11, 22, 0, 0    ; u, v, s, f
    
    
    
