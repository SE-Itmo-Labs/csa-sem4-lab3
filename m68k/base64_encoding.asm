.data

.org 0x88

; buf:             .byte  67, '________________________________________________________________000'
buf:             .byte  67, 0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 ,0,0,0
b64:             .byte  64, 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

; IO адреса

input_addr: .word 0x80
output_addr: .word 0x84

; Указатели

buf_ptr: .word 0x88

; Константы

const_0: .word 0x0
const_1: .word 0x1
const_4: .word 0x4
const_A: .word 0xA
const_3F: .word 0x3F
const_FF: .word 0xFF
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
    ; int* b64
    move.l b64, D5
    jsr base64_encode

    
    jmp end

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
    
;                    D3            D4        D5
; void base64_encode(int* buf_ptr, int size, int* b64)
; D0, D1, D2: byte_collection
; D5 - data operations
base64_encode:

    ; Stack allocation

    link A6, 16

    movea.l const_1, A2
    move.l (A2), D0
    add.l D0, D3 ; buf_ptr*++;
    add.l D0, D5 ; b64*++;
    

    move.l D4, -4(A6) ; int size = D4
    move.l D3, -8(A6) ; int buf_ptr* (+1) = D3
    move.l 0x3D, -12(A6) ; const char (4 bytes) ASCII_EQUALITY = '='
    move.l D5, -16(A6) ; int* b64 = D5

    movea.l D5, A5 ; 0xCC

    movea.l const_0, A2
    move.l (A2), D0
    move.l (A2), D1 ; реузльтат
    move.l (A2), D2

    ; получаем биты
    
    movea.l -8(A6), A2

_base64_encode_loop:

    sub.l 0x3, D4
    bmi _base64_encode_2

    move.b (A2)+, D1 ;
    asl.l 8, D1      ;
    move.b (A2)+, D1 ; read 6 bits from buffer
    asl.l 8, D1      ;
    move.b (A2)+, D1 ;
    
    move.l D1, D2    ; copy 6 bits

    ; Будем уменьшать D1 по порядку

    ; 18
    lsr.l 18, D1
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1) 
    ; 12
    move.l D2, D1
    lsr.l 12, D1
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1) 
    ; 6
    move.l D2, D1
    lsr.l 6, D1
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1) 
    ; 0
    move.l D2, D1
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1) 

    and.l 0x0, D1 ; отчистка

    jmp _base64_encode_loop

_base64_encode_2:
    not.l D4
    add.l 0x1, D4 ; ставим счетчик остатка
    
    cmp.l 0x3, D4
    beq _base64_encode_end

    cmp.l 0x1, D4
    beq _base64_encode_one

    cmp.l 0x2, D4
    beq _base64_encode_two

    jmp _base64_encode_endloop

_base64_encode_one:
    
    ; Читаем 1 байт
    movea.l const_0, A2
    move.l (A2), D1
    move.b (A2)+, D1
    
    asl.l 4, D1            ; Добиваем нулями до 12 бит
    move.l D1, D2

    ; Выводим 2 символа B64
    lsr.l 6, D1            ; 1-й (биты 11-6)
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1)
    
    move.l D2, D1          ; 2-й (биты 5-0)
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1)
    
    move.b -12(A6), (A1)   ; Дописываем '='
    move.b -12(A6), (A1)   ; Дописываем вторую '='
    jmp _base64_encode_end

    jmp _base64_encode_endloop

_base64_encode_two:

    ; Читаем 2 байта и пакуем в 16 бит
    movea.l const_0, A2
    move.l (A2), D1
    move.b (A2)+, D1
    asl.l 8, D1
    move.b (A2)+, D1
    
    asl.l 2, D1            ; Добиваем нулями до 18 бит
    move.l D1, D2

    ; Выводим 3 символа B64
    lsr.l 12, D1           ; 1-й (биты 17-12)
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1)
    
    move.l D2, D1          ; 2-й (биты 11-6)
    lsr.l 6, D1
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1)
    
    move.l D2, D1          ; 3-й (биты 5-0)
    and.l 0x3F, D1
    move.b 0(A5, D1), (A1)
    
    move.b -12(A6), (A1)   ; Дописываем '='
    jmp _base64_encode_end

    jmp _base64_encode_endloop

_base64_encode_endloop:
    
    sub.l 0x1, D4
    bmi _base64_encode_end

    move.b -12(A6), (A1)
    jmp _base64_encode_endloop

_base64_encode_end:
    unlk A6
    rts
end:
    halt