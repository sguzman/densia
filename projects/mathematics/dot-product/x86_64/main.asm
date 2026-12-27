; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    vector resq 20000
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    lea r12, [vector]
    xor ebx, ebx
.read:
    call nextint
    jc .loaded
    mov [r12 + rbx*8], rax
    inc rbx
    jmp .read
.loaded:
    shr rbx, 1                 ; vector length
    xor r13d, r13d
    xor r14d, r14d
.loop:
    cmp r14, rbx
    jae .done
    ; Address second vector at index length + i.
    mov rcx, [r12 + r14*8]
    mov rdx, rbx
    add rdx, r14
    imul rcx, [r12 + rdx*8]
    add r13, rcx
    inc r14
    jmp .loop
.done:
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
