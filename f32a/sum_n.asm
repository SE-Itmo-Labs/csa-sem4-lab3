.data

input_addr:      .word  0x80
output_addr:     .word  0x84

\ Константы

const_0: .word 0x0
const_1: .word 0x1
const_error:     .word  0xCCCCCCCC


.text
.org 0x88


_start:
    @p output_addr b!

    

    halt

test:
    ;