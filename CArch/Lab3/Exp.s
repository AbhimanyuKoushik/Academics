.data
.section
.text

ExponentialStart:
    li x10, 1   # Hardwire to 1 always
    li x1,  5  # Number of terms
    li x2,  1   # Numbers of terms calculated
    li x3,  1   # Factorial
    li x4,  -2  # x
    li x5,  -2  # Storing x so that we can modify x 
    li x6,  1   # e^x, to store result
    
    # Converting all of them to float
    # Including counter as they are used in factorial
    fcvt.d.w f10, x10
    fcvt.d.w f1, x1
    fcvt.d.w f2, x2
    fcvt.d.w f3, x3
    fcvt.d.w f4, x4
    fcvt.d.w f5, x5
    fcvt.d.w f6, x6

Exponential:
    # Exit if no_of_terms < no_of_terms_calculated
    blt x1, x2, Exit

    fdiv.d f7, f4, f3  # store (x/factorial)
    fadd.d f6, f6, f7  # result += x/factorial
    fmul.d f4, f4, f5  # xnew = xold * x

    addi   x2, x2, 1   # no_of_terms_calc += 1
    fadd.d f2, f2, f10 # Same but in float
    fmul.d f3, f3, f2  # factorial(n) = factorial(n-1)*n

    # Go to start of the loop
    beq x0, x0, Exponential

Exit:
    ecall