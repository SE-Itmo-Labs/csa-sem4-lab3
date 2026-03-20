.data
.org 0x0100

output_addr:            .word 0x84
input_addr:             .word 0x80

; constants
const_zero:             .word 0
const_1:                .word 0x1


; program
word_temp:              .word 0x0
while_counter:          .word 0x0 ; 1 т.к. включая бит длины слова
buffer:      .word 31 

lowercase_start:        .word 0x61
lowercase_end:           .word 0x7A
ascii_offset_or_whitespace: .word 0x20
pascal_whitespace:        .word 0x5f

.text
; .org 0x0100
_start:     
    clv

; upper_case_pstr -- Convert a Pascal string to upper case
;
; input params:
;   - string_addr
;
upper_case_pstr:
    
    ; первичная загрузка длины
    load input_addr ; 0x84 -> ACC
    load_acc ; Достаем длину слова
    store_ind output_addr ; записываем в вывод длину слова
    store while_counter ; + загружаем длину в цикл

    sub buffer ; Записываем разницу с буффером
    not
    add const_1  ; меняем знак числа
    store buffer ; сохраняем 

    load while_counter

    beqz while_buffer_filling ; Если длина по умолчанию 0, то jump end
    
    ; цикл 
while:
    load input_addr ; input_addr -> ACC
    load_acc        ; MEM[input_addr] -> ACC
    store word_temp ; store[mem_temp]

whitespace_check:
    sub ascii_offset_or_whitespace
    bnez while_1_5

    load pascal_whitespace
    store word_temp
    jmp while_2

while_1_5:
    load word_temp
    sub lowercase_start
    ble while_2
    
    load word_temp
    sub lowercase_end
    beqz while_2
    bgt while_2

while_bit_shift:
    load word_temp
    sub ascii_offset_or_whitespace
    store word_temp

while_2:
    load word_temp
    store_ind output_addr

    load while_counter
    sub const_1
    store while_counter

    beqz while_buffer_filling

    jmp while
    
while_buffer_filling:

    load pascal_whitespace
    store_ind output_addr
    
    load buffer
    sub const_1
    store buffer

    bnez while_buffer_filling
end:

    halt