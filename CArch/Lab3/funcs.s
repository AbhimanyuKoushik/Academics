.data

.word 10, 
      7, 0x3f800000, 5,        # invalid code -> NaN
      0, 0x3f800000, 0        # zero terms -> NaN
      1, 0x3f800000, -5       # negative terms (-5) -> NaN
      4, 0x00000000, 5        # 1/x with x=0 -> NaN
      3, 0xbf800000, 5        # ln(-1) -> NaN
      0, 0x7fc00000, 5        # input NaN -> NaN
      0, 0x7f800000, 5        # exp(+Inf) -> +Inf
      1, 0x2f2b3b9a, 3        # sin(1e-7), small x -> ~x
      0, 0x41200000, 6       # exp(10) truncated -> ~21950.37885
      0, 0x3f800000, 10       # exp(1) many terms -> ~e
.text

# 0, 1, -1, Nan in Floats as we use them a lot
addi t0, x0, 1
addi t1, x0, -1
lui t2, 0x7fc00
fcvt.s.w fs1, x0 # Float 0
fcvt.s.w fs2, t0 # Float 1
fcvt.s.w fs3, t1 # Float -1
fmv.w.x fs4, t2  # Float NaN

# Loading Addresses
lui gp, 0x10000
addi s0, gp, 0x200

# Loading number of times function needs to be executed
lw s1, 0(gp)

# Updating address to next number
addi gp, gp, 4

# Going to the Main Loop
MainLoop: 
    # If no of functions to be executed is 0, return
    beq s1, x0, Completed

    # Reset s2 to 0
    add s2, x0, x0

    # Load function code, x, no of terms into a0, fa0, a1
    lw a0, 0(gp)
    flw fa0, 4(gp)
    lw a1, 8(gp)

    # Calculate the Output, output stored in fa0
    jal ra, CallFunction

    # Update address
    addi gp, gp, 12

    # As we executed it one time
    # no of functions to be executed is decremented by 1
    addi s1, s1, -1

    # Same the result in memory
    fsw fa0, 0(s0)

    # Update memory location
    addi s0, s0, 4

    # Continue the Loop
    jal x0, MainLoop

# Purpose of this function is to check FunctionCode, 
# no of terms ad if they are proper calculate result and return
CallFunction:
    bge x0, a1, ReturnNaN
    feq.s t0, fa0, fs4
    blt x0, t0, ReturnNaN 

    # SelectFunction selects which function we have to use
    # and calls that function with given input
    addi sp, sp, -32
    sd ra, 0(sp)

    # Note result is stored in fa0
    jal ra, SelectFunction

    ld ra, 0(sp)
    addi sp, sp, 32

    # Return fa0
    jalr x0, 0(ra) 

    ReturnNaN:
        fadd.s fa0, fs4, fs4
        jalr x0, 0(ra)

SelectFunction:
    # We will check Convergence in individual functions
    # As they differ in each for each function
    # The arguements are a0, fa0 and a1, result should be in fa0
    beq a0, x0, CallExponential
    addi a0, a0, -1
    beq a0, x0, CallSine
    addi a0, a0, -1
    beq a0, x0, CallCos
    addi a0, a0, -1
    beq a0, x0, CallLoge
    addi a0, a0, -1
    beq a0, x0, CallInv

    # Implicit Checking of function code
    # Return Nan directly if a0 not in 0,1,2,3,4
    fadd.s fa0, fs4, fs4
    jalr x0, 0(ra)

    CallExponential:
        addi sp, sp, -32
        sd ra, 0(sp)

        add a0, a1, x0
        # Result in fa0
        jal ra, ExpStart

        addi sp, sp, 32
        ld ra, 0(sp)
        jalr x0, 0(ra)
    
    CallSine:
        addi sp, sp, -32
        sd ra, 0(sp)

        add a0, a1, x0
        # Result in fa0
        jal ra, SineStart

        addi sp, sp, 32
        ld ra, 0(sp)
        jalr x0, 0(ra)

    CallCos:
        addi sp, sp, -32
        sd ra, 0(sp)

        add a0, a1, x0
        # Result in fa0
        jal ra, CosStart

        addi sp, sp, 32
        ld ra, 0(sp)
        jalr x0, 0(ra)
    
    CallLoge:
        addi sp, sp, -32
        sd ra, 0(sp)

        add a0, a1, x0
        # Result in fa0
        jal ra, LogeStart

        addi sp, sp, 32
        ld ra, 0(sp)
        jalr x0, 0(ra)
    
    CallInv:
        addi sp, sp, -32
        sd ra, 0(sp)

        add a0, a1, x0
        # Result in fa0
        jal ra, InvStart

        addi sp, sp, 32
        ld ra, 0(sp)
        jalr x0, 0(ra)

ExpStart:
    fadd.s ft0, fs1, fs1 # Storing result
    jal x0, Exponential

Exponential:
    # Exit if no_of_terms < no_of_terms_calculated
    blt a0, x0, Exit

    # Saving the arguements in stack before calling Power
    addi sp, sp, -32
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    sw  a0, 12(sp)
    sd ra, 20(sp)

    # Calling the Power function
    jal ra, Power
    fadd.s ft1, fa0, fs1 # The value gets saved in fa0, saving to ft1

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    lw  a0, 12(sp)
    ld ra, 20(sp)
    addi sp, sp, 32

    # Saving the arguement a0, ft in stack before calling Factorial
    addi sp, sp, -16
    sw  a0, 0(sp)
    sd ra, 4(sp)

    # Need to find factorial in arguement a0
    jal ra, Factorial
    add t0, a0, x0 # The value gets saved in a0, saving to t0

    # Restoring the value and clearing stack
    lw a0, 0(sp)
    ld ra, 4(sp)
    addi sp, sp, 16

    # For division, we need to convert integer type factorial to float type factorial
    fcvt.s.w ft2, t0

    fdiv.s ft3, ft1, ft2  # store (x^n/n!)
    fadd.s ft0, ft0, ft3  # result += x^n/n!

    addi a0, a0, -1 # Subtract a0 by 1

    # Go to start of the loop
    jal x0, Exponential

SineStart:
    fadd.s ft0, fa0, fs1 # Storing result
    fadd.s ft1, fa0, fs1 # To get -(arg^2)

    addi t0, x0, 1 # No of terms calculated

    fmul.s ft1, ft1, ft1
    fmul.s ft1, ft1, fs3 # ft1 = -(arg^2)

Sine:
    # Exit if no_of_terms < no_of_terms_calculated
    bge t0, a0, Exit

    # Saving the arguements in stack before calling Power
    addi sp, sp, -32
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    fsw ft1, 8(sp)
    sw  a0, 12(sp)
    sw  t0, 16(sp)
    sd ra, 20(sp)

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
    ld ra, 20(sp)
    addi sp, sp, 32

    fmul.s ft2, fa0, ft2 # To get fa0 * (-fa0^2)^n

    # Saving the arguement a0, in stack before calling Factorial
    addi sp, sp, -32
    sw  a0, 0(sp)
    sw  t0, 4(sp)
    sd ra, 8(sp)

    # Need to find factorial in arguement a0
    slli a0, t0, 1
    addi a0, a0, 1
    jal ra, Factorial
    add t1, a0, x0 # The value gets saved in a0, saving to t0

    # Restoring the value and clearing stack
    lw a0, 0(sp)
    lw t0, 4(sp)
    ld ra, 8(sp)
    addi sp, sp, 32

    # For division, we need to convert integer type factorial to float type factorial
    fcvt.s.w ft3, t1

    fdiv.s ft4, ft2, ft3  # store (x^n/n!)
    fadd.s ft0, ft0, ft4  # result += x^n/n!

    addi t0, t0, 1 # add t0 by 1

    # Go to start of the loop
    jal x0, Sine

CosStart:
    fadd.s ft0, fs2, fs1

    addi t0, x0, 1 # No of terms calculated

    fmul.s fa0, fa0, fa0
    fmul.s fa0, fa0, fs3

Cosine:
    # Exit if no_of_terms < no_of_terms_calculated
    bge t0, a0, Exit

    # Saving the arguements in stack before calling Power
    addi sp, sp, -32
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    sw  a0, 8(sp)
    sw t0, 12(sp)
    sd ra, 20(sp)

    # Calling the Power function
    add a0, t0, x0
    jal ra, Power # Computing fa0^a0 which is (-x^2)^n
    fadd.s ft1, fa0, fs1 # The value gets saved in fa0, saving to ft1

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    lw  a0, 8(sp)
    lw  t0, 12(sp)
    ld ra, 20(sp)
    addi sp, sp, 32

    # Saving the arguement a0, in stack before calling Factorial
    addi sp, sp, -32
    sw  a0, 0(sp)
    sw  t0, 4(sp)
    sd ra, 8(sp)

    # Need to find factorial in arguement a0
    slli a0, t0, 1
    jal ra, Factorial
    add t1, a0, x0 # The value gets saved in a0, saving to t0

    # Restoring the value and clearing stack
    lw a0, 0(sp)
    lw t0, 4(sp)
    ld ra, 8(sp)
    addi sp, sp, 32

    # For division, we need to convert integer type factorial to float type factorial
    fcvt.s.w ft2, t1

    fdiv.s ft3, ft1, ft2  # store (x^n/n!)
    fadd.s ft0, ft0, ft3  # result += x^n/n!

    addi t0, t0, 1 # Subtract a0 by 1

    # Go to start of the loop
    jal x0, Cosine

LogeStart:
    fle.s t0, fa0, fs1
    blt x0, t0, LogReturnNaN 

    fsub.s ft0, fa0, fs2 # One term is already calculated
    addi t0, x0, 1 # No of terms calculated
    fsub.s fa0, fs2, fa0 # x = 1-x
    
    jal x0, Loge

    LogReturnNaN:
        fadd.s fa0, fs4, fs4
        jalr x0, 0(ra) 

Loge:
    # Exit if no_of_terms < no_of_terms_calculated
    bge t0, a0, Exit

    addi t0, t0, 1 # add t0 by 1

    # Saving the arguements in stack before calling Power
    addi sp, sp, -32
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    sw  a0, 12(sp)
    sd ra, 16(sp)

    # Calling the Power function
    add a0, t0, x0
    jal ra, Power
    fadd.s ft1, fa0, fs1 # The value gets saved in fa0, saving to ft1

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    lw  a0, 12(sp)
    ld ra, 16(sp)
    addi sp, sp, 32

    fcvt.s.w ft2, t0
    fdiv.s ft2, ft1, ft2 
    fsub.s ft0, ft0, ft2  # result += x^n/n!

    # Go to start of the loop
    jal x0, Loge

InvStart:
    feq.s t0, fa0, fs1
    blt x0, t0, InvReturnNaN 

    fadd.s ft0, fs1, fs2
    addi t0, x0, 1 # No of terms calculated
    fsub.s fa0, fs2, fa0 # x = 1-x

    jal x0, Inverse

    InvReturnNaN:
        fadd.s fa0, fs4, fs4
        jalr x0, 0(ra)

Inverse:
    # Exit if no_of_terms < no_of_terms_calculated
    bge t0, a0, Exit

    # Saving the arguements in stack before calling Power
    addi sp, sp, -32
    fsw fa0, 0(sp)
    fsw ft0, 4(sp)
    sw  a0, 12(sp)
    sd ra, 16(sp)

    # Calling the Power function
    add a0, t0, x0
    jal ra, Power
    fadd.s ft1, fa0, fs1 # The value gets saved in fa0, saving to ft1

    # Restoring values and clearing stack
    flw fa0, 0(sp)
    flw ft0, 4(sp)
    lw  a0, 12(sp)
    ld ra, 16(sp)
    addi sp, sp, 32

    fadd.s ft0, ft0, ft1  # result += x^n/n!

    addi t0, t0, 1 # add t0 by 1

    # Go to start of the loop
    jal x0, Inverse

Exit:
    fadd.s fa0, ft0, fs1
    jalr x0, 0(ra)

Completed:
    ecall

# Helper functions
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