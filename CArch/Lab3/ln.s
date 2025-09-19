.data
.text

addi t0, x0, 1
fcvt.s.w fs1, x0 # Float 0
fcvt.s.w fs2, t0 # Float 1
fcvt.s.w fs3, t1 # Float -1

lui sp, 0x10000

LogeStart:
    li a0, 3678   # x 
    li a1, 10000
    
    # Converting all of them to float
    fcvt.s.w fa0, a0
    fcvt.s.w fa1, a1
    fdiv.s fa0, fa0, fa1
    fsub.s ft0, fa0, fs2 # One term is already calculated

    fsub.s fa0, fs2, fa0 # x = 1-x

    # Number of terms is an integer
    li a0, 15  # Number of terms

Loge:
    # Exit if no_of_terms < no_of_terms_calculated
    bge t0, a0, Exit

    addi t0, t0, 1 # add t0 by 1

    # Saving the arguements in stack before calling Power
    addi sp, sp, -12
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    sw  a0, 12(sp)

    # Calling the Power function
    add a0, t0, x0
    jal ra, Power
    fadd.s ft1, fa0, fs1 # The value gets saved in fa0, saving to ft1

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    lw  a0, 12(sp)
    addi sp, sp, 16

    fcvt.s.w ft2, t0
    fdiv.s ft2, ft1, ft2 
    fsub.s ft0, ft0, ft2  # result += x^n/n!

    # Go to start of the loop
    jal x0, Loge

Exit:

    jal x0, Exit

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