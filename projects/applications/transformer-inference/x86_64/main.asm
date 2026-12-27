; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    embeddings db 1,0, 0,1, -1,1, 1,-1
    positions db 0,0, 1,0, 0,1, -1,0
section .bss
    scratch resq 1
    key0 resq 128
    key1 resq 128
    val0 resq 128
    val1 resq 128
    query resq 1
    current resq 2
    sums resq 2
    logits resq 3
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r12, rax               ; sequence length
    xor r13d, r13d             ; current position
.token:
    cmp r13, r12
    jae .done
    call nextint
    lea r8, [embeddings + rax*2]
    movsx r9, byte [r8]
    movsx r10, byte [r8 + 1]
    mov rax, r13
    and eax, 3
    lea r8, [positions + rax*2]
    movsx rax, byte [r8]
    add r9, rax                ; x0
    movsx rax, byte [r8 + 1]
    add r10, rax               ; x1
    mov [current], r9
    mov [current + 8], r10
    mov [val0 + r13*8], r9
    mov [val1 + r13*8], r10
    mov [key0 + r13*8], r9
    sub r9, r10
    mov [key1 + r13*8], r9
    mov rax, [current]
    add rax, [current + 8]     ; query 0
    mov [query], rax
    mov qword [sums], 0
    mov qword [sums + 8], 0
    xor ebx, ebx               ; total weight
    xor r14d, r14d             ; key index
.attend:
    mov rax, [query]
    imul rax, [key0 + r14*8]
    mov rcx, [current + 8]
    imul rcx, [key1 + r14*8]
    add rax, rcx
    sar rax, 1
    cmp rax, -4
    jge .upper
    mov rax, -4
.upper:
    cmp rax, 4
    jle .weight
    mov eax, 4
.weight:
    lea ecx, [rax + 4]
    mov edx, 1
    shl rdx, cl
    add rbx, rdx
    mov rax, [val0 + r14*8]
    imul rax, rdx
    add [sums], rax
    mov rax, [val1 + r14*8]
    imul rax, rdx
    add [sums + 8], rax
    inc r14
    cmp r14, r13
    jbe .attend
    mov rax, [sums]
    mov rcx, rbx
    call floor_div
    mov r8, rax                ; context 0
    mov rax, [sums + 8]
    mov rcx, rbx
    call floor_div
    mov r9, rax                ; context 1
    mov r10, [current]
    add r10, r8
    add r10, r9                ; h0
    mov r11, [current + 8]
    sub r11, r8
    add r11, r9                ; h1
    mov r8, r10
    sub r8, r11
    xor eax, eax
    test r8, r8
    cmovs r8, rax              ; f0
    mov r9, r11
    add r9, r9
    sub r9, r10
    inc r9
    test r9, r9
    cmovs r9, rax              ; f1
    mov rax, r10
    add rax, r8
    dec rax                    ; z0
    mov rcx, r11
    add rcx, r8
    add rcx, r9               ; z1
    mov [logits], rax
    lea rdx, [rcx + 1]
    mov [logits + 8], rdx
    sub rax, rcx
    dec rax
    mov [logits + 16], rax
    xor ebx, ebx
.print:
    mov rax, [logits + rbx*8]
    call printint
    inc rbx
    cmp rbx, 3
    jb .print
    inc r13
    jmp .token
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

section .text
; Signed division by positive rcx, rounded down.
floor_div:
    cqo
    idiv rcx
    test rdx, rdx
    jns .quotient
    dec rax
.quotient:
    ret
