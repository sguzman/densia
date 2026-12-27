; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    matrix resq 8
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    ; Read A and B in row-major order.
    lea r12, [matrix]
    xor ebx, ebx
.read:
    call nextint
    mov [r12 + rbx*8], rax
    inc rbx
    cmp rbx, 8
    jb .read
    xor r13d, r13d
    xor ebx, ebx               ; row
.row:
    xor r14d, r14d             ; column
.column:
    mov rax, rbx
    shl rax, 1
    mov rcx, [r12 + rax*8]
    imul rcx, [r12 + r14*8 + 32]
    mov rdx, [r12 + rax*8 + 8]
    imul rdx, [r12 + r14*8 + 48]
    add rcx, rdx
    lea rax, [rbx*2 + 1]
    add rax, r14
    imul rcx, rax
    add r13, rcx
    inc r14
    cmp r14, 2
    jb .column
    inc rbx
    cmp rbx, 2
    jb .row
    mov rax, r13
    call printint
    jmp .return
.return:
    xor eax, eax
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; Return signed integer in rax, carry set at EOF.
nextint:
    sub rsp, 8
    lea rdi, [fmt_in]
    lea rsi, [scratch]
    xor eax, eax
    call scanf
    add rsp, 8
    cmp eax, 1
    jne .eof
    mov rax, [scratch]
    clc
    ret
.eof:
    stc
    ret

printint:
    sub rsp, 8
    mov rsi, rax
    lea rdi, [fmt_out]
    xor eax, eax
    call printf
    add rsp, 8
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
