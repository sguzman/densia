; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    filtered resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r12, rax               ; samples
    call nextint
    mov r13, rax               ; seed
    call nextint
    mov r14, rax               ; gain
    call nextint
    mov rbx, rax               ; feedback
    mov qword [filtered], 0
.loop:
    test r12, r12
    jz .done
    imul r13, r13, 48271
    mov rax, r13
    xor edx, edx
    mov ecx, 2147483647
    div rcx
    mov r13, rdx
    mov rax, r13
    xor edx, edx
    mov ecx, 511
    div rcx
    sub rdx, 255               ; noise
    mov rax, [filtered]
    imul rax, rbx
    mov ecx, 4
    sub rcx, rbx
    imul rdx, rcx
    add rax, rdx
    sar rax, 2
    mov [filtered], rax
    imul rax, r14
    sar rax, 8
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
