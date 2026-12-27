; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    ops resq 1000
    args resq 1000
    code resq 1000
    stack resq 1000
    cursor resq 1
    written resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r14, rax               ; x
    call nextint
    mov r13, rax               ; nodes
    xor ebx, ebx
.read:
    cmp rbx, r13
    jae .compile
    call nextint
    mov [ops + rbx*8], rax
    call nextint
    mov [args + rbx*8], rax
    inc rbx
    jmp .read
.compile:
    mov qword [cursor], 0
    mov qword [written], 0
    call emit_node
    xor r12d, r12d             ; instruction pointer
    xor r13d, r13d             ; stack depth
.execute:
    cmp r12, [written]
    jae .done
    mov rax, [code + r12*8]
    inc r12
    test rax, rax
    jns .push
    cmp rax, -5
    je .variable
    cmp rax, -4
    je .negate
    dec r13
    mov rcx, [stack + r13*8]   ; right
    dec r13
    mov rdx, [stack + r13*8]   ; left
    cmp rax, -1
    je .add
    cmp rax, -2
    je .sub
    imul rdx, rcx
    jmp .result
.add:
    add rdx, rcx
    jmp .result
.sub:
    sub rdx, rcx
.result:
    mov [stack + r13*8], rdx
    inc r13
    jmp .execute
.variable:
    mov rax, r14
.push:
    mov [stack + r13*8], rax
    inc r13
    jmp .execute
.negate:
    neg qword [stack + r13*8 - 8]
    jmp .execute
.done:
    mov rax, [stack]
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

; Recursively emit postfix bytecode from the prefix node stream.
section .text
emit_node:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    mov r12, [cursor]
    inc qword [cursor]
    mov rbx, [ops + r12*8]
    test rbx, rbx
    jz .literal
    cmp rbx, 1
    je .varcode
    call emit_node
    cmp rbx, 5
    je .emit
    call emit_node
    jmp .emit
.varcode:
    mov rax, -5
    jmp .write
.emit:
    mov rax, 1
    sub rax, rbx
    jmp .write
.literal:
    mov rax, [args + r12*8]
.write:
    mov rcx, [written]
    mov [code + rcx*8], rax
    inc qword [written]
    pop r12
    pop rbx
    pop rbp
    ret
