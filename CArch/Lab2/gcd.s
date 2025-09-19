.data
.dword 3, 12, 3, 125, 50, 32, 126
.text

lui x3,0x10000
addi x4,x3,0
addi x5,x3,0x200
ld  x11,0(x4)
#li x11,1
addi x4,x4,8

outer:
    beq x11,x0,done
    ld x26,0(x4)
    ld x27,8(x4)
    #li x26, 48    # first number
    #li x27, 18    # second number

    addi x4,x4,126
    #checking for both are zeros are not
    or x28,x26,x27
    beq x28,x0,zero_case
    li x9,0
common:
    or x28,x26,x27
    andi x28,x28,1
    bne x28,x0,odd_a
    srli x26,x26,1
    srli x27,x27,1
    addi x9,x9,1
    jal x0,common
odd_a:
    andi x28,x26,1
    beq x28,x0,shift_a
    jal x0,loop
shift_a:
    srli x26,x26,1
    jal x0,odd_a
loop:
    beq x27,x0,exit
    andi x28,x27,1
    beq x28,x0,shift_b
    bgeu x27,x26,no_swap
    addi x10,x26,0
    addi x26,x27,0
    addi x27,x10,0
no_swap:
    sub x27,x27,x26
    jal x0,loop
shift_b:
    srli x27,x27,1
    jal x0,loop
exit:
    sll x26,x26,x9
    jal x0,store
zero_case:
    li x26,0
store:
    sd x26,0(x5)
    addi x5,x5,8
    addi x11,x11,-1
    jal x0,outer
done:
    jal x0,done