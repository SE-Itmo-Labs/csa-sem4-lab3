    .data
input_addr:      .word  0x80
output_addr:     .word  0x84

    .text
    .org     0x100

_start:
    lui      t0, %hi(input_addr)
    halt
    addi     t0, t0, %lo(input_addr)
    lw       t0, 0(t0)
    lw       a0, 0(t0)

    jal      ra, reverse_bits

    lui      t0, %hi(output_addr)
    addi     t0, t0, %lo(output_addr)
    lw       t0, 0(t0)
    sw       a0, 0(t0)

    halt

reverse_bits:
    mv       t0, a0
    mv       a0, zero
    addi     t1, zero, 32
    addi     t2, zero, 1
    addi     t4, zero, 1

_rev_loop:
    beqz     t1, _rev_done
    sll      a0, a0, t4
    and      t3, t0, t2
    or       a0, a0, t3
    srl      t0, t0, t4
    addi     t1, t1, -1
    j        _rev_loop

_rev_done:
    jr       ra