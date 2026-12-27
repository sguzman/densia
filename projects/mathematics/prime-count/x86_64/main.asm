; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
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
    call nextint
    mov r12, rax
    xor r14d, r14d
    mov ebx, 2
.candidate:
    cmp rbx, r12
    ja .done
    mov r13d, 2
.divide:
    mov rax, r13
    imul rax, r13
    cmp rax, rbx
    ja .prime
    mov rax, rbx
    xor edx, edx
    div r13
    test rdx, rdx
    jz .next
    inc r13
    jmp .divide
.prime:
    inc r14
.next:
    inc rbx
    jmp .candidate
.done:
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
