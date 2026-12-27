; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, calloc, free, pow
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    fmt_double db "%lf", 0
    one dq 1.0
    half dq 0.5
    exponent dq 1.5
    timestep dq 0.01
    scale dq 1000000.0
section .bss
    scratch resq 1
    realbuf resq 1
    delta resq 2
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
    mov r12, rax               ; body count
    call nextint
    mov r13, rax               ; steps
    mov rdi, r12
    mov esi, 40
    call calloc
    test rax, rax
    jz .error
    mov r15, rax
    xor r14d, r14d
.read:
    cmp r14, r12
    jae .step
    xor ebx, ebx
.field:
    call nextdouble
    imul rcx, r14, 40
    add rcx, r15
    movsd [rcx + rbx*8], xmm0
    inc rbx
    cmp rbx, 5
    jb .field
    inc r14
    jmp .read
.step:
    test r13, r13
    jz .output
    xor r14d, r14d             ; i
.body:
    cmp r14, r12
    jae .advance
    xor ebx, ebx               ; j
.pair:
    cmp rbx, r12
    jae .nextbody
    cmp rbx, r14
    je .nextpair
    imul r8, r14, 40
    add r8, r15
    imul r9, rbx, 40
    add r9, r15
    movsd xmm2, [r9]
    subsd xmm2, [r8]
    movsd [delta], xmm2
    movsd xmm3, [r9 + 8]
    subsd xmm3, [r8 + 8]
    movsd [delta + 8], xmm3
    movsd xmm0, [one]
    movapd xmm4, xmm2
    mulsd xmm4, xmm2
    addsd xmm0, xmm4
    mulsd xmm3, xmm3
    addsd xmm0, xmm3
    movsd xmm1, [exponent]
    call pow
    imul r8, r14, 40
    add r8, r15
    imul r9, rbx, 40
    add r9, r15
    movapd xmm1, xmm0
    movsd xmm0, [r9 + 32]
    divsd xmm0, xmm1
    mulsd xmm0, [timestep]
    movsd xmm2, [delta]
    mulsd xmm2, xmm0
    addsd xmm2, [r8 + 16]
    movsd [r8 + 16], xmm2
    movsd xmm2, [delta + 8]
    mulsd xmm2, xmm0
    addsd xmm2, [r8 + 24]
    movsd [r8 + 24], xmm2
.nextpair:
    inc rbx
    jmp .pair
.nextbody:
    inc r14
    jmp .body
.advance:
    xor r14d, r14d
.update:
    cmp r14, r12
    jae .nextstep
    imul r8, r14, 40
    add r8, r15
    movsd xmm0, [r8 + 16]
    mulsd xmm0, [timestep]
    addsd xmm0, [r8]
    movsd [r8], xmm0
    movsd xmm0, [r8 + 24]
    mulsd xmm0, [timestep]
    addsd xmm0, [r8 + 8]
    movsd [r8 + 8], xmm0
    inc r14
    jmp .update
.nextstep:
    dec r13
    jmp .step
.output:
    xor r14d, r14d
.outbody:
    cmp r14, r12
    jae .finish
    xor ebx, ebx
.outfield:
    imul r8, r14, 40
    add r8, r15
    movsd xmm0, [r8 + rbx*8]
    mulsd xmm0, [scale]
    addsd xmm0, [half]
    cvttsd2si rax, xmm0
    cvtsi2sd xmm1, rax
    ucomisd xmm1, xmm0
    jbe .rounded
    dec rax
.rounded:
    call printint
    inc rbx
    cmp rbx, 4
    jb .outfield
    inc r14
    jmp .outbody
.finish:
    mov rdi, r15
    call free
    xor eax, eax
    jmp .restore
.error:
    mov eax, 1
.restore:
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

section .text
nextdouble:
    sub rsp, 8
    lea rdi, [fmt_double]
    lea rsi, [realbuf]
    xor eax, eax
    call scanf
    movsd xmm0, [realbuf]
    add rsp, 8
    ret
