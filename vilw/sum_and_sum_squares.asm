.text
 .org 0x90

_start:
    addi a0, zero, 0x80 / nop / nop / nop
    addi a1, zero, 0x84 / nop / nop / nop

    addi s9, zero, 1 / addi s10, zero, 31 / nop / nop
    addi s11, zero, -1 / nop / nop / nop
    srl s11, s11, s9 / nop / nop / nop

    nop / nop / lw t5, 0(a0) / nop

    nop / nop / nop / blt t5, zero, minus_one_case

    addi t0, zero, 0 / addi t1, zero, 0 / nop / nop
    addi t2, zero, 0 / addi t3, zero, 0 / nop / nop

    nop / nop / nop / beq t5, zero, loop_end

loop_start:
    addi t5, t5, -1 / nop / lw t6, 0(a0) / nop

    mul t4, t6, t6 / mulh s1, t6, t6 / nop / nop

    srl a2, t0, s10 / srl a3, t6, s10 / nop / nop
    and a4, t0, s11 / and a5, t6, s11 / nop / nop
    srl a6, t2, s10 / srl a7, t4, s10 / nop / nop
    and s3, t2, s11 / and s4, t4, s11 / nop / nop

    add a4, a4, a5 / add a2, a2, a3 / nop / nop
    add s3, s3, s4 / add a6, a6, a7 / nop / nop

    srl a4, a4, s10 / srl s3, s3, s10 / nop / nop
    sra s2, t6, s10 / nop / nop / nop

    add a2, a2, a4 / add a6, a6, s3 / nop / nop
    srl a2, a2, s9 / srl a6, a6, s9 / nop / nop

    add t0, t0, t6 / add t2, t2, t4 / nop / nop
    add t1, t1, s2 / add t3, t3, s1 / nop / nop

    add t1, t1, a2 / add t3, t3, a6 / nop / bne t5, zero, loop_start

loop_end:
    sra a2, t0, s10 / srl a4, t2, s10 / nop / nop

    sub a3, t1, a2 / or a5, t3, a4 / nop / nop

    or a6, a3, a5 / nop / nop / nop

    nop / nop / nop / bne a6, zero, overflow_case

    nop / nop / sw t0, 0(a1) / nop
    nop / nop / sw t2, 0(a1) / nop
    nop / nop / nop / halt

minus_one_case:
    addi a3, zero, -1 / nop / nop / nop
    nop / nop / sw a3, 0(a1) / nop
    nop / nop / nop / halt

overflow_case:
    lui a3, 0xCCCCC / nop / nop / nop
    addi a3, a3, 0xCCC / nop / nop / nop
    nop / nop / sw a3, 0(a1) / nop
    nop / nop / nop / halt