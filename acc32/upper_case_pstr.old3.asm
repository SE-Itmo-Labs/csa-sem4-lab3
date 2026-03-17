.data
.org 0x0100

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




.text
; .org 0x0100
_start:
    load const_0
    clc ; Убрать 3 строчки на проде
    clv

read_loop:
    load input_addr    ; ACC = 0x80
    load_acc

    store word_temp

    ; Проверка на стоп-символ
    sub const_newline
    beqz upper_case_pstr

    ; Вычисляем адрес: temp_buffer + counter
    load buffer_addr
    add char_counter
    store buffer_temp_addr ; Сохраняем текущий временный адрес буфера

    load word_temp
    store_ind buffer_temp_addr

    load char_counter
    add const_1
    store char_counter

    jmp read_loop  

upper_case_pstr: ; Входное значение ACC тут сразу ноль, так как проверка newline

    load char_counter
    store word_amount
    ; а тут надо сделать нулем текущий счетчик
    load const_0
    store char_counter


    load word_amount
    store_ind output_addr
    sub buffer
    not
    add const_1
    store buffer
    ; store_ind output_addr ; ДЛЯ ОТЛАДКИ

    ; load char_counter ; надо ли? Проверка на ноль, пока уберу
    ; beqz end ; 

while:
    ;; ПЕРЕДЕЛАТЬ ВЕСЬ ЭТОТ БЛОК

    load buffer_addr

    add char_counter

    ; store_ind output_addr
    ; halt

    store buffer_temp_addr

    ; load buffer_temp_addr - символ уже загружен из прошлой команды
    load_acc
    and const_bitmask ; С ЭТОГО МОМЕНТА  ЗАГРУЖЕН ИСХОДНЫЙ СИМВОЛ В БУФЕР
    store word_temp
    ; store_ind output_addr
    ; halt
    
check:
    sub lowercase_start
    ble while_2

    load word_temp
    sub lowercase_end
    beqz while_2
    bgt while_2   ; >= 0

bit_shift:
    load word_temp
    sub const_whitespace
    store word_temp

while_2:

    load word_temp
    store_ind output_addr
    
    load char_counter ; i
    add const_1
    store char_counter

    sub word_amount

    beqz while_buffer_filling
    ; beqz end  

    jmp while

while_buffer_filling:

    load const_pascal_filler
    store_ind output_addr
    
    load buffer
    sub const_1
    store buffer

    bnez while_buffer_filling

end:
    halt