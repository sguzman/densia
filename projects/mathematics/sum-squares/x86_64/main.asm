; System V AMD64, NASM Intel syntax. Link with libc for printf.
default rel
global main
extern printf

section .rodata
    format db "%ld", 10, 0

section .text
main:
    push rbp
    mov rbp, rsp
    xor eax, eax                ; sum
    xor ecx, ecx                ; i
.loop:
    cmp ecx, 10000
    jae .done
    mov rdx, rcx
    imul rdx, rcx
    add rax, rdx
    inc ecx
    jmp .loop
.done:
    mov rsi, rax
    lea rdi, [format]
    xor eax, eax                ; no vector arguments to printf
    call printf
    xor eax, eax
    pop rbp
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
