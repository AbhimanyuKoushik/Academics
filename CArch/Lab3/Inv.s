.data
.section
.text

InvStart:
    li x11, -1  # Hardwire to -1 always
    li x12, -1  # For computing (-1)^n
    li x10, 1   # Hardwire to 1 always
    li x1,  50  # Number of terms
    li x2,  1   # Numbers of terms calculated
    li x4,  1  # x
    li x5,  1  # Storing x so that we can modify x 
    li x6,  1   # 1/x, to store result

    li x15, 11
    li x16, 100
    fcvt.d.w f0, x15   # f0 = 11
    fcvt.d.w f1, x16   # f1 = 10
    fdiv.d f4, f0, f1  # f2 = x = 1.1
    fdiv.d f5, f0, f1  # f2 = x = 1.1
    
    # Converting all of them to float
    # Including counter as they are used in factorial
    fcvt.d.w f10, x10
    fcvt.d.w f11, x11
    fcvt.d.w f12, x12
    fcvt.d.w f1, x1
    fcvt.d.w f2, x2
    #fcvt.d.w f4, x4
    fadd.d f4, f4, f11
    #fcvt.d.w f5, x5
    fadd.d f5, f5, f11
    fcvt.d.w f6, x6

Inv:
    # Exit if no_of_terms < no_of_terms_calculated
    blt x1, x2, Exit

    fmul.d f7, f4, f12
    fmul.d f12, f12, f11
    fadd.d f6, f6, f7  # result += (-1)^n(x-1)^n
    fmul.d f4, f4, f5  # xnew = xold * (x-1)
    addi   x2, x2, 1   # no_of_terms_calc += 1

    # Go to start of the loop
    beq x0, x0, Inv

Exit:
    ecall