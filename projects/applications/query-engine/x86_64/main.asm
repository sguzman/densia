; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    weights resq 8
    counts resq 8
    sums resq 8
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r12, rax               ; threshold
    call nextint
    mov r13, rax               ; records
.loop:
    test r13, r13
    jz .output
    call nextint
    mov r14, rax               ; kind
    call nextint
    mov rbx, rax               ; group
    call nextint
    test r14, r14
    jnz .probe
    mov [weights + rbx*8], rax
    jmp .next
.probe:
    cmp rax, r12
    jl .next
    mov rcx, [weights + rbx*8]
    test rcx, rcx
    jz .next
    imul rax, rcx
    inc qword [counts + rbx*8]
    add [sums + rbx*8], rax
.next:
    dec r13
    jmp .loop
.output:
    xor ebx, ebx
.print:
    mov rax, [counts + rbx*8]
    call printint
    mov rax, [sums + rbx*8]
    call printint
    inc rbx
    cmp rbx, 8
    jb .print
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
