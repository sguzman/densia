; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    inputvec resq 4
    hidden resq 3
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r12, rax
.loop:
    test r12, r12
    jz .done
    xor ebx, ebx
.read:
    call nextint
    mov [inputvec + rbx*8], rax
    inc rbx
    cmp rbx, 4
    jb .read
    mov rax, [inputvec]
    imul rax, 8
    mov rcx, [inputvec + 8]
    imul rcx, -4
    add rax, rcx
    mov rcx, [inputvec + 16]
    imul rcx, 12
    add rax, rcx
    sar rax, 4
    add rax, 2
    test rax, rax
    jns .h0
    xor eax, eax
.h0:
    mov [hidden], rax
    mov rax, [inputvec]
    imul rax, -8
    mov rcx, [inputvec + 8]
    imul rcx, 16
    add rax, rcx
    mov rcx, [inputvec + 16]
    imul rcx, 4
    add rax, rcx
    mov rcx, [inputvec + 24]
    imul rcx, -12
    add rax, rcx
    sar rax, 4
    sub rax, 3
    test rax, rax
    jns .h1
    xor eax, eax
.h1:
    mov [hidden + 8], rax
    mov rax, [inputvec + 8]
    imul rax, 8
    mov rcx, [inputvec + 16]
    imul rcx, -16
    add rax, rcx
    mov rcx, [inputvec + 24]
    imul rcx, 4
    add rax, rcx
    sar rax, 4
    inc rax
    test rax, rax
    jns .h2
    xor eax, eax
.h2:
    mov [hidden + 16], rax
    mov rax, [hidden]
    imul rax, 12
    mov rcx, [hidden + 8]
    imul rcx, -8
    add rax, rcx
    mov rcx, [hidden + 16]
    imul rcx, 4
    add rax, rcx
    sar rax, 4
    inc rax
    call printint
    mov rax, [hidden]
    imul rax, -4
    mov rcx, [hidden + 8]
    imul rcx, 8
    add rax, rcx
    mov rcx, [hidden + 16]
    imul rcx, 16
    add rax, rcx
    sar rax, 4
    sub rax, 2
    call printint
    dec r12
    jmp .loop
.done:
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
