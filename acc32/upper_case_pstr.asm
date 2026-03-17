.data

.org 0x0

buf: .byte 32, 'HELLO___________________________'


; Адреса
input_addr:              .word 0x80
output_addr:             .word 0x84
buffer_temp_addr:        .word 0x0       ; Для косвенной адресации
buffer_addr:             .word 0xE0 ; 0xE0 32-33 бита


; константы
const_1:         .word 0x1
const_0:         .word 0x0
const_newline:   .word 0x0A
const_whitespace: .word 0x20 ; OR ascii word offset
const_pascal_filler: .word 0x5f
const_bitmask:       .word 0x000000FF

; фильтры
lowercase_start:        .word 0x61
lowercase_end:           .word 0x7A

; счетчики
char_counter:    .word 0x0
buffer:          .word 32

; Другое
word_temp:       .word 0x0
word_amount:    .word 0x0


.org 0x100

.text
; .org 0x0100
_start:
    load const_0
    clc ; Убрать 3 строчки на проде
    clv

read_loop:

   halt


end:
    halt