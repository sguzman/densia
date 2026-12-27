; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, calloc, free
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    argval resq 1
    temp resq 9
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r14, rax               ; instruction count
    mov rdi, rax
    mov esi, 72
    call calloc
    test rax, rax
    jz .error
    mov r12, rax               ; polynomial stack
    xor r13d, r13d             ; depth
.loop:
    test r14, r14
    jz .output
    call nextint
    mov rbx, rax               ; opcode
    call nextint
    mov [argval], rax
    dec r14
    cmp rbx, 2
    jb .push
    cmp rbx, 5
    jae .unary
    ; a and b are adjacent stack entries.
    dec r13
    imul r8, r13, 72
    add r8, r12                ; b
    sub r8, 72                 ; a
    lea r9, [r8 + 72]          ; b
    cmp rbx, 4
    je .multiply
    xor ecx, ecx
.combine:
    mov rax, [r9 + rcx*8]
    cmp rbx, 2
    jne .subtract
    add [r8 + rcx*8], rax
    jmp .advance
.subtract:
    sub [r8 + rcx*8], rax
.advance:
    inc ecx
    cmp ecx, 9
    jb .combine
    jmp .loop
.multiply:
    lea rdi, [temp]
    xor eax, eax
    mov ecx, 9
    rep stosq
    xor r10d, r10d             ; i
.outer:
    mov rax, [r8 + r10*8]
    xor r11d, r11d             ; j
.inner:
    lea rcx, [r10 + r11]
    mov rdx, rax
    imul rdx, [r9 + r11*8]
    add [temp + rcx*8], rdx
    inc r11
    lea rdx, [r10 + r11]
    cmp rdx, 9
    jb .inner
    inc r10
    cmp r10, 9
    jb .outer
    mov rdi, r8
    lea rsi, [temp]
    mov ecx, 9
    rep movsq
    jmp .loop
.push:
    imul rdi, r13, 72
    add rdi, r12
    mov r8, rdi
    xor eax, eax
    mov ecx, 9
    rep stosq
    cmp rbx, 1
    je .variable
    mov rax, [argval]
    mov [r8], rax
    jmp .pushed
.variable:
    mov qword [r8 + 8], 1
.pushed:
    inc r13
    jmp .loop
.unary:
    imul r8, r13, 72
    lea r8, [r12 + r8 - 72]
    cmp rbx, 5
    jne .evaluate
    xor ecx, ecx
.derivative:
    mov rax, [r8 + rcx*8 + 8]
    lea rdx, [rcx + 1]
    imul rax, rdx
    mov [r8 + rcx*8], rax
    inc ecx
    cmp ecx, 8
    jb .derivative
    mov qword [r8 + 64], 0
    jmp .loop
.evaluate:
    xor eax, eax
    mov ecx, 8
.horner:
    imul rax, [argval]
    add rax, [r8 + rcx*8]
    dec ecx
    jns .horner
    mov [r8], rax
    xor ecx, ecx
.clear:
    inc ecx
    mov qword [r8 + rcx*8], 0
    cmp ecx, 8
    jb .clear
    jmp .loop
.output:
    xor r13d, r13d
.print:
    mov rax, [r12 + r13*8]
    call printint
    inc r13
    cmp r13, 9
    jb .print
    mov rdi, r12
    call free
    jmp .return
.error:
    mov eax, 1
    jmp .restore
.return:
    xor eax, eax
.restore:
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
