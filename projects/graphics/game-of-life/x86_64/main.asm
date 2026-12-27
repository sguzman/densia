; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    pixels resq 16384
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r12, rax               ; side length
    imul rax, rax
    mov r14, rax               ; input length
    lea rbx, [pixels]
    xor r13d, r13d
.read:
    call nextint
    mov [rbx + r13*8], rax
    inc r13
    cmp r13, r14
    jb .read
    xor r13d, r13d             ; output row
.row:
    mov rax, r12
    sub rax, 2
    cmp r13, rax
    jae .done
    xor r14d, r14d             ; output column
.column:
    mov rax, r12
    sub rax, 2
    cmp r14, rax
    jae .nextrow
    mov rax, r13
    imul rax, r12
    add rax, r14
    lea r8, [rbx + rax*8]
    mov r9, r8
    xor r10d, r10d
    mov ecx, 3
.sumrow:
    add r10, [r9]
    add r10, [r9 + 8]
    add r10, [r9 + 16]
    lea r9, [r9 + r12*8]
    dec ecx
    jnz .sumrow
    cmp r10, 3
    je .alive
    cmp r10, 4
    jne .dead
    cmp qword [r8 + r12*8 + 8], 1
    je .alive
.dead:
    xor eax, eax
    jmp .emit
.alive:
    mov eax, 1
.emit:
    call printint
    inc r14
    jmp .column
.nextrow:
    inc r13
    jmp .row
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
