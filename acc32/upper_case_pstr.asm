
; https://wrench.edu.swampbuds.me/report/b82f3c0c-95ee-47ec-90cb-899fc779b958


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
mask_FFFFFF:     .word  0xFFFFFF00
mask_FF:         .word  0x000000FF
const_error:     .word  0xCCCCCCCC

    ; фильтры
lowercase_start: .word  0x61
lowercase_end:   .word  0x7A

    ; Другое
word_temp:       .word  0x0
word_amount:     .word  0x0


    .text
    .org         0x0100

_start:
 ; read loop, цикл чтения из потока

    ; проверка на переполнение
    load         ptr
    sub          const_1
    sub          const_whitespace
    beqz         error                       ; уходим в ошибку, если ptr == 33

    load         input_addr                  ; чтение из ввода
    load_acc
    store        word_temp

    sub          const_newline               ; проверка на стоп-символ
    beqz         output


    load         word_temp                   ; проверка нижней границы
    sub          lowercase_start
    ble          while_2

    load         word_temp                   ; проверка верхней границы
    sub          lowercase_end
    beqz         while_2
    bgt          while_2                     ; >= 0

    load         word_temp                   ; если значение в диапазоне (строчные  буквы),
    sub          const_whitespace            ; сместить и сделать символ заглавным
    store        word_temp

while_2:
 ; продолжение цикла после проверок

    load         word_temp

    add          const_bitmask               ; загружаем данные в буфер, при этом учитываем заполнение 5f 5f 5f
    store_ind    ptr

    load         ptr
    add          const_1                     ; ptr -= 1
    store        ptr

    jmp          _start

output:
 ; сохранение количества символов в буфер + количество символов в word_amount

    load         const_0
    load_acc
    and          mask_FFFFFF
    add          ptr
    sub          const_1
    store_ind    const_0
    and          mask_FF
    add          const_1
    store        word_amount

    load         const_1
    store        ptr

output_loop:
 ; цикл вывода в output из буфера

    sub          word_amount                 ; проверка, что все символы выведены (по длине слова)
    beqz         end

    load         ptr                         ; вывод в output из буфера первой тетрады (маска)
    load_acc
    and          mask_FF
    store_ind    output_addr

    load         ptr
    add          const_1                     ; ptr -= 1
    store        ptr

    jmp          output_loop

error:
 ; вывод ошибки в output
    load         const_error
    store_ind    output_addr

end:
 ; метка на конец программы
    halt
