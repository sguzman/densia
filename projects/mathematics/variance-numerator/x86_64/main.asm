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
    xor ebx, ebx               ; n
    xor r12d, r12d             ; sum
    xor r13d, r13d             ; squares
.loop:
    call nextint
    jc .done
    inc rbx
    add r12, rax
    imul rax, rax
    add r13, rax
    jmp .loop
.done:
    imul r13, rbx
    imul r12, r12
    sub r13, r12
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
