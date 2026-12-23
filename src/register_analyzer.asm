%include "io64.inc"

section .data
    value_a dq 100
    value_b dq 250
    value_c dq 500
    byte_data db 0x3A
    word_data dw 0x1234
     
section .bss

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
    
    
    
    pop rbx
    xor rax, rax
    ret