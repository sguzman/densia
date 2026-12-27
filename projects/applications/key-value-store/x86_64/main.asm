; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    present resq 64
    values resq 64
    key resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r12, rax               ; operations
    xor r13d, r13d             ; count
    lea rbx, [present]
.loop:
    test r12, r12
    jz .done
    call nextint
    mov r14, rax               ; opcode
    call nextint
    mov [key], rax
    call nextint
    mov r8, [key]
    cmp r14, 3
    je .count
    cmp r14, 0
    je .set
    cmp r14, 2
    je .delete
    cmp qword [rbx + r8*8], 0
    je .missing
    mov r14, [values + r8*8]
    jmp .success
.set:
    cmp qword [rbx + r8*8], 0
    jne .replace
    inc r13
.replace:
    mov qword [rbx + r8*8], 1
    mov r14, rax
    mov [values + r8*8], rax
    jmp .success
.delete:
    cmp qword [rbx + r8*8], 0
    je .missing
    mov qword [rbx + r8*8], 0
    dec r13
.missing:
    xor eax, eax
    call printint
    xor eax, eax
    call printint
    jmp .advance
.count:
    mov r14, r13
.success:
    mov eax, 1
    call printint
    mov rax, r14
    call printint
.advance:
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
