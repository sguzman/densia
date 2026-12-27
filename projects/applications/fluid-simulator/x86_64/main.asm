; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    grid resq 4096
    index resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8
    call nextint
    mov r12, rax               ; width
    call nextint
    mov r13, rax               ; height
    call nextint
    mov r14, rax               ; ticks
    mov rbx, r12
    imul rbx, r13              ; size
    xor ecx, ecx
.read:
    mov [index], rcx
    call nextint
    mov rcx, [index]
    mov [grid + rcx*8], rax
    inc rcx
    cmp rcx, rbx
    jb .read
.tick:
    test r14, r14
    jz .output
    xor r15d, r15d             ; parity
.vertical:
    mov r8, r15                ; row
.vrow:
    cmp r8, r13
    jae .vnext
    xor r9d, r9d               ; column
.vcol:
    cmp r9, r12
    jae .vadvance
    mov rax, r8
    imul rax, r12
    add rax, r9                ; top index
    mov rcx, r8
    inc rcx
    cmp rcx, r13
    jb .vnowrap
    xor ecx, ecx
.vnowrap:
    imul rcx, r12
    add rcx, r9                ; bottom index
    mov rdx, [grid + rax*8]
    test rdx, rdx
    js .vskip
    mov r10, [grid + rcx*8]
    test r10, r10
    js .vskip
    mov r11, 255
    sub r11, r10
    cmp rdx, r11
    cmovl r11, rdx
    sub [grid + rax*8], r11
    add [grid + rcx*8], r11
.vskip:
    inc r9
    jmp .vcol
.vadvance:
    add r8, 2
    jmp .vrow
.vnext:
    inc r15
    cmp r15, 2
    jb .vertical
    xor r15d, r15d
.horizontal:
    xor r8d, r8d
.hrow:
    cmp r8, r13
    jae .hnext
    mov r9, r15
.hcol:
    cmp r9, r12
    jae .hadvance
    mov rax, r8
    imul rax, r12
    add rax, r9
    mov rcx, r9
    inc rcx
    cmp rcx, r12
    jb .hnowrap
    xor ecx, ecx
.hnowrap:
    imul rdx, r8, 1
    imul rdx, r12
    add rcx, rdx
    mov rdx, [grid + rax*8]
    test rdx, rdx
    js .hskip
    mov r10, [grid + rcx*8]
    test r10, r10
    js .hskip
    add rdx, r10
    mov r10, rdx
    sar rdx, 1
    sub r10, rdx
    mov [grid + rax*8], rdx
    mov [grid + rcx*8], r10
.hskip:
    add r9, 2
    jmp .hcol
.hadvance:
    inc r8
    jmp .hrow
.hnext:
    inc r15
    cmp r15, 2
    jb .horizontal
    dec r14
    jmp .tick
.output:
    xor r13d, r13d
.print:
    cmp r13, rbx
    jae .done
    mov rax, [grid + r13*8]
    call printint
    inc r13
    jmp .print
.done:
    jmp .return
.return:
    xor eax, eax
    add rsp, 8
    pop r15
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
