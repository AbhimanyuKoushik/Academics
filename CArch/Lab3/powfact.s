.data
.section
.text

addi a0, x0, 15
addi a1, x0, 3

fcvt.s.w fa0, a0 # Arguement 1
fcvt.s.w fa1, a1 # Arguement 2

addi t0, x0, 1
fcvt.s.w fs1, x0 # Float 0
fcvt.s.w fs2, t0 # Float 1

jal ra, Factorial

Exit:
    jal x0, Exit

Factorial:
    add t0, a0, x0
    beq t0, x0, Return1
    FactLoop:
        addi t0, t0, -1
        bge x0, t0, ExitFact
        mul a0, a0, t0
        jal x0, FactLoop
    ExitFact:
        jalr x0, 0(ra)
    Return1:
        addi a0, x0, 1
        jalr x0, 0(ra)

Power:
    fadd.s ft0, fa0, fs1
    fadd.s ft1, fs1, fs2
    PowerLoop:
        bge x0, a1, ExitPower
        fmul.s ft1, ft0, ft1
        addi a1, a1, -1
        jal x0, PowerLoop  
    ExitPower:
        fadd.s fa0, ft1, fs1
        jalr x0, 0(ra)
        