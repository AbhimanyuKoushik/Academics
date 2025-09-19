.data
.text

addi t0, x0, 1
fcvt.s.w fs1, x0 # Float 0
fcvt.s.w fs2, t0 # Float 1

lui sp, 0x10000

ExponentialStart:
    li a0, -1   # x 
    li t0, 0   # e^x, to store result
    
    # Converting all of them to float
    fcvt.s.w fa0, a0
    fcvt.s.w ft0, t0

    # Number of terms is an integer
    li a0, 10  # Number of terms

Exponential:
    # Exit if no_of_terms < no_of_terms_calculated
    blt a0, x0, Exit

    # Saving the arguements in stack before calling Power
    addi sp, sp, -12
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    sw  a0, 12(sp)

    # Calling the Power function
    jal ra, Power
    fadd.s ft1, fa0, fs1 # The value gets saved in fa0, saving to ft1

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    lw  a0, 12(sp)
    addi sp, sp, 16

    # Saving the arguement a0, ft in stack before calling Factorial
    addi sp, sp, -4
    sw  a0, 0(sp)

    # Need to find factorial in arguement a0
    jal ra, Factorial
    add t0, a0, x0 # The value gets saved in a0, saving to t0

    # Restoring the value and clearing stack
    lw a0, 0(sp)
    addi sp, sp, 4

    # For division, we need to convert integer type factorial to float type factorial
    fcvt.s.w ft2, t0

    fdiv.s ft3, ft1, ft2  # store (x^n/n!)
    fadd.s ft0, ft0, ft3  # result += x^n/n!

    addi a0, a0, -1 # Subtract a0 by 1

    # Go to start of the loop
    jal x0, Exponential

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