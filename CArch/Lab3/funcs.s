.section .data

.word 2, 1, 0x31800000, 5
.text

lui x3, 0x10000
addi x3, x3, 16

li s1, 1   # Hardwire to 1 always
li s2, -1  # Hardwire to -1 always
li s3, -1  # For computing (-1)^n
# li a0,  -1  # x
flw fa0, 0(x3) 
# li a1,  10  # Number of terms
lw a1, 4(x3)
add t2, a1, zero

fcvt.d.w fs1, s1
fcvt.d.w fs2, s2
fcvt.d.w fs3, s3
fcvt.d.s fa0, fa0
fcvt.d.w ft2, t2

ExponentialStart:
    li t0,  1   # Numbers of terms calculated
    li t1,  1   # Factorial
    li t3,  1   # e^x, to store result
    
    # Converting all of them to float
    # Including counter as they are used in factorial
    
    fcvt.d.w ft0, t0
    fcvt.d.w ft1, t1
    fcvt.d.w ft3, t3

Exponential:
    # Exit if no_of_terms < no_of_terms_calculated
    blt a1, t0, Exit

    fdiv.d ft4, fa1, ft1  # store (x/factorial)
    fadd.d ft3, ft3, ft4  # result += x/factorial
    fmul.d fa1, fa1, ft2  # xnew = xold * x

    addi   t0, t0, 1   # no_of_terms_calc += 1
    fadd.d ft0, ft0, fs1 # Same but in float
    fmul.d ft1, ft1, ft0  # factorial(n) = factorial(n-1)*n

    # Go to start of the loop
    jal x0, Exponential

CosStart:
    li t0,  2   # Numbers of terms calculated
    li t1,  2   # Factorial 
    li t3,  1   # cos(x), to store result
    
    # Converting all of them to float
    # Including counter as they are used in factorial
    
    fcvt.d.w ft0,  t0
    fcvt.d.w ft1,  t1
    fcvt.d.w ft3,  t3
    fmul.d fa0, fa0, fa0 # Storing x^2
    fmul.d ft2, ft2, ft2 

Cosine:
    # Exit if no_of_terms < no_of_terms_calculated
    blt a1, t0, Exit

    fdiv.d ft4, fa1, ft1  # store (x/factorial)
    fmul.d ft4, ft4, fs3
    fmul.d fs3, fs3, fs2
    fadd.d ft3, ft3, ft4  # result += x/factorial
    fmul.d fa1, fa1, ft2  # xnew = xold * x^2

    addi   t0, t0, 1   # no_of_terms_calc += 1
    fadd.d ft0, ft0, fs1 # Same but in float
    fmul.d ft1, ft1, ft0  # factorial(n) = factorial(n-1)*n
    fadd.d ft0, ft0, fs1 # Incrementing twice
    fmul.d ft1, ft1, ft0  # factorial(n+1) = factorial(n-1)*n*(n+1)
    # Go to start of the loop
    jal x0, Cosine


Exit:
    fcvt.s.d fa0, ft3