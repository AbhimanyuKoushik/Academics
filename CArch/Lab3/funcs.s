.data
.section
.text

li x31, 1

li x10, 1 # Hardwire to 1
li x11, -1 # Hardwire to -1
li x12, -1 # For computing (-1)^n
li x1,  15  # Number of terms
lui x4, 0x40092        # x4 = 0x40092000
addi x4, x4, 507     # x4 = 0x400921FB

slli x4, x4, 31        # shift left to make room for lower 32 bits
slli x4, x4, 1

# Now build the lower 32 bits (0x54442EEA) piece-by-piece
lui x5, 0x54442      # x4 |= 0x544 → bottom bits now 0x00000544
ori x5, x5, 234      # x4 |= 0x42E
addi x6, x6, 14
slli x6, x6, 8

or x4, x4, x5      # x4 |= 0xEEA
or x4, x4, x6

# li x4,  0  # x
add x5, x4, x0 # Storing x so that we can modify x   

beq x31, x10, CosStart

ExponentialStart:
    li x2,  1   # Numbers of terms calculated
    li x3,  1   # Factorial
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

CosStart:
    li x2,  2   # Numbers of terms calculated
    li x3,  2   # Factorial
    li x6,  1   # cos(x), to store result
    
    # Converting all of them to float
    # Including counter as they are used in factorial
    fcvt.d.w f10, x10
    fcvt.d.w f11, x11
    fcvt.d.w f12, x12
    fcvt.d.w f1,  x1
    fcvt.d.w f2,  x2
    fcvt.d.w f3,  x3
    fmv.d.x f4,  x4
    fmv.d.x f5,  x5
    fcvt.d.w f6,  x6
    fmul.d f4, f4, f4 # Storing x^2
    fmul.d f5, f5, f5

Cosine:
    # Exit if no_of_terms < no_of_terms_calculated
    blt x1, x2, Exit

    fdiv.d f7, f4, f3  # store (x/factorial)
    fmul.d f7, f7, f12
    fmul.d f12, f12, f11
    fadd.d f6, f6, f7  # result += x/factorial
    fmul.d f4, f4, f5  # xnew = xold * x^2

    addi   x2, x2, 1   # no_of_terms_calc += 1
    fadd.d f2, f2, f10 # Same but in float
    fmul.d f3, f3, f2  # factorial(n) = factorial(n-1)*n
    fadd.d f2, f2, f10 # Incrementing twice
    fmul.d f3, f3, f2  # factorial(n+1) = factorial(n-1)*n*(n+1)
    # Go to start of the loop
    beq x0, x0, Cosine

Exit:
    ecall