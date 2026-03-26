.data

input_addr:      .word  0x80
output_addr:     .word  0x84

\ Константы

const_0: .word 0x0
const_1: .word 0x1
const_31: .word 31
const_error: .word  0xCCCCCCCC
const_FF:    .word 0xFFFFFFFF
const_32FF:  .word 0x7FFFFFFF
const_4FF:   .word 0xFFFF0000


.text
.org 0x88


_start:
    @p input_addr  b! @b

    dup
    @p const_32FF
    +                   
    @p const_1
    +

    -if error
    dup
    if error

    dup
    @p const_4FF
    +
    -if overflow_error
        
    sum_n

    @p output_addr b! !b

    end ;

error:
    @p const_FF
    @p output_addr b! !b
    end ;

overflow_error:
    @p const_error
    @p output_addr b! !b

end:
    halt

\ входные данные dataStack:
\ dataStack = [n]

\ выходные данные dataStack:
\ dataStack = [result]

sum_n:

    dup \ [n, n] 
    @p const_1 \ [n, n, 1]
    and \ [n, mode]
    
    if sum_n_odd \ переход если четное число

    \ нечетный случай | S = (n + 1) \ 2 * n

    dup \ [n, n]

    @p const_1 \ [n, n, 1]
    + \ [n, n + 1]
    2/ \ [n, (n + 1)/2]

    sum_n_end ;

sum_n_odd: \ четный случай | S = (n \ 2) * (n + 1)
    dup \ [n, n]
    2/ \ [n, n/2]
    over \ [n/2, n]
    
    @p const_1
    + \ [n/2, n + 1] - готовые данные для умножения

sum_n_end:
    multiply
    ;

\ Входные данные dataStack:
\ dataStack = [X, Y] / требуется регистр A

\ Выходные данные dataStack:
\ [result]

multiply:

    a!

   @p const_0
   @p const_31

   >r

multiply_loop:
    +*
    next multiply_loop

    drop
    drop
    a

    ;