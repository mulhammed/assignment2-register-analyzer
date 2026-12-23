%include "io64.inc"

section .data
    value_a dq 100
    value_b dq 250
    value_c dq 500
    byte_data db 0x3A
    word_data dw 0x1234
    
    numbers dq 10, 20, 30, 40, 50
    
    bit_a db 0x3C
    bit_b db 0x0F
     
section .bss
    direct_first resq 1
    indirect_first resq 1
    indexed_third resq 1
    second_value resq 1
    third_value resq 1
    fifth_value resq 1
    
    and_result resb 1
    or_result resb 1
    xor_result resb 1
    not_result resb 1

section .text
global main
main:
    mov rbp, rsp; for correct debugging
    push rbx

    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]
   
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD
   
    mov rbx, 0x123456789ABCDEF0
    mov rcx, rbx
    mov rdx, rbx
    
    mov bh, 0x11
    mov cl, 0x22
    mov dh, 0x33
    
    mov bx, 0x4455
    mov cx, 0x6677
    mov dx, 0x8899

    mov ebx, 250
    mov ecx, 100
    mov edx, 0x1234
    
    
    ;addressing modes
    mov rax, rbx ;register adressing
    ;immediate addressing
    mov rcx, 100
    mov rdx, 0x1234
    
    mov rax, [numbers] ;direct memory addressing
    mov [direct_first], rax
    
    ;register indirect addressing
    lea rbx, [numbers]
    mov rax, [rbx]
    mov [indirect_first], rax
    
    ;based-indexed addr
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_third], rax
    
    ;diplacement and indexed addr
    mov rax, [rbx + 8]
    mov [second_value], rax

    mov rax, [rbx + 16]
    mov [third_value], rax

    mov rax, [rbx + rcx*8 + 16]
    mov [fifth_value], rax
    
    
    ;zero flag
    mov rax, 25
    sub rax, 25

    ;carry and sign flags
    mov ax, 3
    sub ax, 5

    ;overflow flag
    mov al, 127
    add al, 1
    
    
    
    ;AND
    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    ;OR
    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

    ;XOR
    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    ;NOT
    mov al, [bit_a]
    not al
    mov [not_result], al
    
    pop rbx
    xor rax, rax
    ret