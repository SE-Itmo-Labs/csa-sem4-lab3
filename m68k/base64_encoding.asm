.data

.org 0x0

buf:             .byte  67, '________________________________________________________________000'

; IO адреса

input_addr: .word 0x80
output_addr: .word 0x84

; Указатели

buf_ptr: .word 0x0

; Константы

const_1: .word 0x0
const_0: .word 0x0
const_A: .word 0xA
const_CC: .word 0xCCCCCCCC

; Прочее

stack_start: .word 0x3E8 ; Либо так, либо поправить адрес после конца программы

; Mapping регистров:
; A7 - SP
; A6 - Временный адрес для адрессаций
; D6 - значение по адресу

; D3 - D5 - __fastcall данные, остальное в стек; использование внутри подпрограмм;
; A3 - A5 - __fastcall указатели, остальное в стек; использование внутри подпрограмм;

; D2 A2 - просто general использование, почти как ACC

; D0 A0 D1 A1 - IO

; Порядок: D3 A3 D4 A4 D5 A5 ; stack_data

.text

.org 0x88

_start:
    movea.l   input_addr, A0 ; SP <- mem[input_addr] или mem[A0]
    move.l    (A0), D0

    movea.l   output_addr, A1
    move.l    (A1), D1  ; SP <- mem[output_addr] или mem[A1]

    movea.l stack_start, A7 
    movea.l (A7), A7 ; SP <- mem[stack_start] или mem[A7]

    movea.l const_0, A6
    move.l (A6), D6
    move.l D6, -(A7) ; result buffer

    ; read_cstr
    ; int* buf_ptr
    movea.l buf_ptr, A3

    jsr read_cstr

    

    ; link A6, -16

; uint read_cstr(int* buf_addr) -> uint amount (error -1)
; input: 
read_cstr:
    move.l    (A0), D2



    ; move.b 0x80, D0

    halt
    rts
end:
    halt