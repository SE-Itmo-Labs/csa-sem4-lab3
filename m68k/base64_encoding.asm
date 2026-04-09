.data

.org 0x2

buf:             .byte  67, '________________________________________________________________000'

; IO адреса

input_addr: .word 0x80
output_addr: .word 0x84

; Указатели

buf_ptr: .word 0x2

; Константы

const_4: .word 0x4
const_3: .word 0x3
const_1: .word 0x1
const_0: .word 0x0
const_A: .word 0xA
const_CC: .word 0xCCCCCCCC

; Прочее

stack_start: .word 0x3E8 ; Либо так, либо поправить адрес после конца программы

; Mapping регистров:
; A7 - SP
; A6 - stack frame pointer, Временный адрес для адрессаций
; D6 - значение по адресу ???

; D3 - D5 - __fastcall данные, остальное в стек; использование внутри подпрограмм;
; A3 - A5 - __fastcall указатели, остальное в стек; использование внутри подпрограмм;

; D0 D1 D2 A2 - просто general использование, почти как ACC

; A0 A1 - IO поинтеры

; Порядок: D3 A3 D4 A4 D5 A5 ; stack_data

.text

.org 0x88

_start:

    movea.l   input_addr, A0 ; SP <- mem[input_addr] или mem[A0]
    move.l    (A0), D0
    movea.l    D0, A0

    movea.l   output_addr, A1
    move.l    (A1), D1  ; SP <- mem[output_addr] или mem[A1]
    movea.l    D1, A1

    movea.l stack_start, A7 
    movea.l (A7), A7 ; SP <- mem[stack_start] или mem[A7]

    move.l D7, -(A7) ; result buffer | в целом, неважно чем заполнять, главное отступ
    
    ; read_cstr
    ; int* buf
    movea.l buf_ptr, A3
    move.l (A3), D3
    ; movea.l (A3), A3
    jsr read_cstr
    
    move.l (A7)+, D0 ; stack_top (amount) -> D0

    ; base64_encoding
    ; int* buf_ptr
    movea.l buf_ptr, A3
    move.l (A3), D3
    ; int amount
    move.l D0, D4
    jsr base64_encode

    
    halt

;                D3
; uint read_cstr(int* buf_ptr) -> uint amount (error -1)
; D0: counter
read_cstr:

    movea.l const_0, A2 
    move.l (A2), D0 ; int counter = 0

    add.l 1, D3
    movea.l D3, A3
    move.l D3, -(A7) ; stack <- buf_addr (real pointer)

_read_cstr_while:
    
    move.l (A0), D2 ; D2 <- mem[A0] (input)

    ; move.l D2, -(A7)
    ; move.l (A7)+, D2

    movea.l const_A, A2
    move.l (A2), D1
    cmp.l D2, D1

    beq _read_cstr_end

    movea.l const_1, A2
    move.l (A2), D1
    add.l D1, D0

    move.b D2, (A3)+

    jmp _read_cstr_while

_read_cstr_end:

    move.l (A7)+, D1

    move.l D0, 4(A7) ; return counter

    rts
    
;                    D3            D4
; void base64_encode(int* buf_ptr, int size)
; D0, D1, D2: byte_collection
; D5 - data operations
base64_encode:

    movea.l const_0, A2
    move.l (A2), D0
    move.l (A2), D1
    move.l (A2), D2

    ; Определим, сколько чего надо считать
    

_base64_encoding_end:

    rts

end:
    halt