; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    csv_fmt db "%ld,%ld,%ld", 0
section .bss
    scratch resq 1
    fields resq 3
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
    xor ebx, ebx
    xor r13d, r13d
    xor r14d, r14d
.loop:
    test r12, r12
    jz .done
    lea rdi, [csv_fmt]
    lea rsi, [fields]
    lea rdx, [fields + 8]
    lea rcx, [fields + 16]
    xor eax, eax
    call scanf
    add rbx, [fields]
    add r13, [fields + 8]
    add r14, [fields + 16]
    dec r12
    jmp .loop
.done:
    mov rax, rbx
    call printint
    mov rax, r13
    call printint
    mov rax, r14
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
