; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, getchar
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    xor ebx, ebx               ; count
    xor r12d, r12d             ; inside word
.loop:
    call getchar
    cmp eax, -1
    je .done
    cmp eax, 10
    je .done
    cmp eax, 32
    je .space
    test r12d, r12d
    jnz .loop
    inc rbx
    mov r12d, 1
    jmp .loop
.space:
    xor r12d, r12d
    jmp .loop
.done:
    mov rax, rbx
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
