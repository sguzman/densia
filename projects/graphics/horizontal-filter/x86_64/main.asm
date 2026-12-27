; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    pixels resq 100000
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    lea r12, [pixels]
    xor ebx, ebx
.read:
    call nextint
    jc .loaded
    mov [r12 + rbx*8], rax
    inc rbx
    jmp .read
.loaded:
    sub rbx, 2
    xor r13d, r13d
.loop:
    cmp r13, rbx
    jae .done
    mov rax, [r12 + r13*8]
    add rax, [r12 + r13*8 + 8]
    add rax, [r12 + r13*8 + 16]
    call printint
    inc r13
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
