.data
.text

addi t0, x0, 1
addi t1, x0, -1
fcvt.s.w fs1, x0 # Float 0
fcvt.s.w fs2, t0 # Float 1
fcvt.s.w fs3, t1 # Float -1

lui sp, 0x80000

SinStart:
    li a0, 3 # x
    li a1, 10
    
    # Converting all of them to float
    fcvt.s.w fa0, a0     # Original arg
    fcvt.s.w fa1, a1
    fdiv.s fa0, fa0, fa1
    fadd.s ft0, fa0, fs1 # Storing result
    fadd.s ft1, fa0, fs1 # To get -(arg^2)

    # Number of terms is an integer
    li a0, 35  # Number of terms
    addi t0, x0, 1 # No of terms calculated

    fmul.s ft1, ft1, ft1
    fmul.s ft1, ft1, fs3 # ft1 = -(arg^2)

Sine:
    # Exit if no_of_terms < no_of_terms_calculated
    bge t0, a0, Exit

    # Saving the arguements in stack before calling Power
    addi sp, sp, -20
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    fsw ft1, 8(sp)
    sw  a0, 12(sp)
    sw  t0, 16(sp)

    # Calling the Power function
    # We should do arg * (-(arg^2))^n n = terms calculated
    add a0, t0, x0
    fadd.s fa0, ft1, fs1
    jal ra, Power # Computing fa0^a0 which is (-x^2)^n
    fadd.s ft2, fa0, fs1 # The value gets saved in fa0, saving to ft2

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    flw ft1, 8(sp)
    lw  a0, 12(sp)
    lw  t0, 16(sp)
    addi sp, sp, 20

    fmul.s ft2, fa0, ft2 # To get fa0 * (-fa0^2)^n

    # Saving the arguement a0, in stack before calling Factorial
    addi sp, sp, -8
    sw  a0, 0(sp)
    sw  t0, 4(sp)

    # Need to find factorial in arguement a0
    slli a0, t0, 1
    addi a0, a0, 1
    jal ra, Factorial
    add t1, a0, x0 # The value gets saved in a0, saving to t0

    # Restoring the value and clearing stack
    lw a0, 0(sp)
    lw t0, 4(sp)
    addi sp, sp, 8

    # For division, we need to convert integer type factorial to float type factorial
    fcvt.s.w ft3, t1

    fdiv.s ft4, ft2, ft3  # store (x^n/n!)
    fadd.s ft0, ft0, ft4  # result += x^n/n!

    addi t0, t0, 1 # add t0 by 1

    # Go to start of the loop
    jal x0, Sine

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
        bge x0, a0, ExitPower
        fmul.s ft1, ft0, ft1
        addi a0, a0, -1
        jal x0, PowerLoop  
    ExitPower:
        fadd.s fa0, ft1, fs1
        jalr x0, 0(ra)
