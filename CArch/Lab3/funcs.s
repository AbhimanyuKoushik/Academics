.section .data

.word 2, 1, 0x3f800000, 5, 0, 0x40000000, 8
.text

# 0, 1, -1, Nan in Floats as we use them a lot
addi t0, x0, 1
addi t1, x0, -1
lui t2, 0x7fc00
fcvt.s.w fs1, x0 # Float 0
fcvt.s.w fs2, t0 # Float 1
fcvt.s.w fs3, t1 # Float -1
fmv.w.x fs4, t2  # Float NaN

# Initialize stackpointer
lui sp, 0x20000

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
    # Calling CheckFunctionCode function
    addi sp, sp, -16
    sd ra, 0(sp)
    # Arguement in a1, so need to store a0 in stack
    sd a0, 8(sp)

    # Arguement in a1, need to keep it in a0
    add a0, a1, x0
    #jal ra, CheckNoTerms

    # Restore a0
    ld ra, 0(sp)
    ld a0, 8(sp)
    addi sp, sp, 16

    # Need to check if the result is Nan
    # For checking Nan, we will use a global variable s2, if any condition doesn't satisfy, we will set s2 to 1
    # At the evaluating function, if s2 is 1, return Nan else continue

    # Input to CheckNan is fa0
    addi sp, sp, -8
    sd ra, 0(sp)

    # jal ra, CheckNan

    ld ra, 0(sp)
    addi sp, sp, 8
 
    # SelectFunction selects which function we have to use
    # and calls that function with given input
    addi sp, sp, -8
    sd ra, 0(sp)

    # Note result is stored in fa0
    jal ra, SelectFunction

    ld ra, 0(sp)
    addi sp, sp, 8

    # Return fa0
    jalr x0, 0(ra) 

SelectFunction:
    # We will check Convergence in individual functions
    # As they differ in each for each function
    # The arguements are a0, fa0 and a1, result should be in fa0
    beq a0, x0, ExponentialStart
    addi a0, a0, -1
    beq a0, x0, SinStart
    addi a0, a0, -1
    beq a0, x0, CosStart
    addi a0, a0, -1
    beq a0, x0, LogeStart
    addi a0, a0, -1
    beq a0, x0, InvStart

    # Implicit Checking of function code
    # Return Nan directly if a0 not in 0,1,2,3,4
    fadd.s fa0, fs4, fs4
    jalr x0, 0(ra)


ExponentialStart:
    addi t0, x0, 0
    fcvt.s.w ft0, t0
    jal x0, Exit

CosStart:
    addi t0, x0, 1
    fcvt.s.w ft0, t0
    jal x0, Exit

SinStart:
    addi t0, x0, 2
    fcvt.s.w ft0, t0
    jal x0, Exit

LogeStart:
    # jal ra, CheckConvergenceLoge
    addi t0, x0, 3
    fcvt.s.w ft0, t0
    jal x0, Exit

InvStart:
    # jal ra, CheckConvergenceInv
    addi t0, x0, 4
    fcvt.s.w ft0, t0
    jal x0, Exit

Exit:
    fadd.s fa0, ft0, fs1
    jalr x0, 0(ra)

Completed:
    ecall