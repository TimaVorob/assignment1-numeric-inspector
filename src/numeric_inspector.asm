%include "io64.inc"

section .data

;memory
byte_value db 0x2A
word_value dw 0x1234
dword_value dd 0x12345678
qword_value dq 0x1122334455667788

;integers
first_number dq 125
second_number dq 8
signed_number dq -37

;a constant
MULTIPLIER equ 3

section .bss
byte_value_c resb 1
word_value_c resw 1
dword_value_c resd 1
qword_value_c resq 1

first_number_c resq 1
second_number_c resq 1
third_number_c resq 1

;arithmetic operations
addition_result resq 1
subtraction_result resq 1
multiplication_result resq 1
quotient resq 1
remainder resq 1
signed_addition_result resq 1

section .text
global main
main:
    mov rbp, rsp; for correct debugging
    mov rbp, rsp
    
    ;moving variables from .data
    ;into registers
    movzx rax, byte [byte_value]
    movzx rbx, word [word_value]
    mov ecx, dword [dword_value]
    mov rdx, qword [qword_value]
    mov rsi, qword [first_number]
    mov rdi, qword [second_number]
    
    ;moving the signed number into
    ;one of the numerated registers
    mov r8, qword [signed_number]
    
    ;moving values from registers 
    ;to variables in .bss 
    mov byte [byte_value_c], al ;smaller register sizes make sure the correct amount of data is passed
    mov word [word_value_c], bx
    mov dword [dword_value_c], ecx
    mov qword [qword_value_c], rdx
    mov qword [first_number_c], rsi
    mov qword [second_number_c], rdi
    
    ;arithmetic operations
    ;addition
    add rsi, rdi
    mov qword [addition_result], rsi
    mov rsi, qword [first_number]
    
    ;subtraction
    sub rsi, rdi
    mov qword [subtraction_result], rsi
    mov rsi, qword [first_number]
    
    ;multiplication
    imul rsi, rdi
    mov qword [multiplication_result], rsi
    mov rsi, qword [first_number]
    
    ;division
    xor rdx, rdx ;zeroeing out
    ;rdx for it to have only the
    ;value of the remainder
    
    mov rax, qword [first_number]
    div rdi
    mov qword [quotient], rax
    mov qword [remainder], rdx
    mov rdi, qword [second_number]
    
    ;signed addition
    add rdi, r8
    mov qword [signed_addition_result], rdi
    mov rdi, qword [second_number]
    
    ;printing out all values, hexadecimal and decimal, using initially uninitialised variables
    
    PRINT_HEX 1, [byte_value_c]
    NEWLINE
    PRINT_HEX 2, [word_value_c]
    NEWLINE
    PRINT_HEX 4, [dword_value_c]
    NEWLINE
    PRINT_HEX 8, [qword_value_c]
    NEWLINE
    PRINT_DEC 8, [first_number_c]
    NEWLINE
    PRINT_DEC 8, [second_number_c]
    NEWLINE
    PRINT_DEC 8, [signed_number]
    NEWLINE
    PRINT_DEC 8, [addition_result]
    NEWLINE
    PRINT_DEC 8, [subtraction_result]
    NEWLINE
    PRINT_DEC 8, [multiplication_result]
    NEWLINE
    PRINT_DEC 8, [quotient]
    NEWLINE
    PRINT_DEC 8, [remainder]
    NEWLINE
    PRINT_DEC 8, [signed_addition_result]
    
    
    xor rax, rax
    ret