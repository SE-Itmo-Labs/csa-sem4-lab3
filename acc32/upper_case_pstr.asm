.data
.org 0x0100

; buf:                    .byte 32, '________________________________'
output_addr:            .word 0x84
input_addr:             .word 0x80
input_ptr:              .word 0x80
output_ptr:             .word 0x84

; constants
const_zero:             .word 0
const_1:                .word 0x1
const_word_size:         .word 4

; program
word_temp:              .word 0x0
while_counter:          .word 0x0

lowercase_start:        .word 0x61
lowercase_end:        .word 0x7A
ascii_offset:          .word 0x20

.text
; .org 0x0100
_start:     
    clc
    clv

; upper_case_pstr -- Convert a Pascal string to upper case
;
; input params:
;   - string_addr
;
upper_case_pstr:
    
    ; первичная загрузка длины
    load input_ptr
    load_acc
    store_ind output_ptr
    store while_counter ; + загружаем длину в цикл

    beqz end ; Если длина по умолчанию 0, то jump end

    load output_ptr
    add const_1
    store output_ptr

    load input_ptr
    add const_1
    store input_ptr
    
    ; цикл ()
while:
    load_acc
    store word_temp

while_first_check:
    sub lowercase_start
    beqz while_end
    bgt while_end

while_second_check:
    load input_ptr

while_sub:
    

while_end:
    load while_counter
    sub const_1

    beq end

    load output_ptr
    add const_1
    store output_ptr

    load input_ptr
    add const_1
    store input_ptr

    jmp while
    
end:
    halt