; https://wrench.edu.swampbuds.me/report/359151fe-0891-44ab-bb0e-163e1c96ea03

    .data

.org             0x0

buf:             .byte  35, '________________________________000'
ptr:             .word  0x1                ; Начинаем с единицы, чтобы не трогать длину

    ; Адреса
input_addr:      .word  0x80
output_addr:     .word  0x84

    ; константы
const_1:         .word  1
const_0:         .word  0
const_newline:   .word  0xA                ; "\n"
const_whitespace: .word  0x20               ; OR ascii word offset OR buffer size
const_bitmask:   .word  0x5F5F5F00
const_testmask:  .word  0xFFFFFF00
const_testmask2: .word  0x000000FF
const_error:     .word  0xCCCCCCCC

    ; фильтры
lowercase_start: .word  0x61
lowercase_end:   .word  0x7A

    ; Другое
word_temp:       .word  0x0
word_amount:     .word  0x0


    .text
    .org         0x0100

_start: ; read loop, цикл чтения из потока

    ; проверка на переполнение
    load         ptr
    sub          const_1
    sub          const_whitespace
    beqz         error

    load         input_addr
    load_acc
    store        word_temp

    sub          const_newline
    beqz         output

    ; check
    load         word_temp
    sub          lowercase_start
    ble          while_2

    load         word_temp
    sub          lowercase_end
    beqz         while_2
    bgt          while_2                     ; >= 0

    ; bit shift
    load         word_temp
    sub          const_whitespace
    store        word_temp

while_2:

    load         word_temp

    add          const_bitmask
    store_ind    ptr

    load         ptr
    add          const_1
    store        ptr

    jmp          _start

output:

    load         const_0
    load_acc
    and          const_testmask
    add          ptr
    sub          const_1
    store_ind    const_0                     ; в ACC ptr
    and          const_testmask2
    add          const_1
    store        word_amount

    load         const_1
    store        ptr

output_loop:

    sub          word_amount
    beqz         end

    load         ptr
    load_acc
    and          const_testmask2

    store_ind    output_addr

    load         ptr
    add          const_1
    store        ptr

    jmp          output_loop

error:
    load         const_error
    store_ind    output_addr

end:
    halt
