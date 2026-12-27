; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    three dq 3.0
    two dq 2.0
    onehalf dq 1.5
    four dq 4.0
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
    mov r12, rax               ; width
    xor r13d, r13d             ; y
.row:
    cmp r13, r12
    jae .done
    xor r14d, r14d             ; x
.pixel:
    cmp r14, r12
    jae .nextrow
    cvtsi2sd xmm7, r12
    cvtsi2sd xmm0, r14
    mulsd xmm0, [three]
    divsd xmm0, xmm7
    subsd xmm0, [two]           ; real(c)
    cvtsi2sd xmm1, r13
    mulsd xmm1, [three]
    divsd xmm1, xmm7
    subsd xmm1, [onehalf]       ; imag(c)
    pxor xmm2, xmm2            ; real(z)
    pxor xmm3, xmm3            ; imag(z)
    xor eax, eax               ; iteration
.iterate:
    cmp eax, 32
    jae .emit
    movapd xmm4, xmm2
    mulsd xmm4, xmm2
    movapd xmm5, xmm3
    mulsd xmm5, xmm3
    movapd xmm6, xmm4
    addsd xmm6, xmm5
    ucomisd xmm6, [four]
    ja .emit
    mulsd xmm3, xmm2
    addsd xmm3, xmm3
    addsd xmm3, xmm1
    subsd xmm4, xmm5
    addsd xmm4, xmm0
    movapd xmm2, xmm4
    inc eax
    jmp .iterate
.emit:
    call printint
    inc r14
    jmp .pixel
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
