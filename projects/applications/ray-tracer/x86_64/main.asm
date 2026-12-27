; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, calloc, free
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    infinity dq 1.0e300
section .bss
    scratch resq 1
    nearest resq 1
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
    mov r12, rax               ; image side
    call nextint
    mov r13, rax               ; spheres
    mov rdi, rax
    mov esi, 40
    call calloc
    test rax, rax
    jz .error
    mov r15, rax
    xor r14d, r14d
.read:
    cmp r14, r13
    jae .render
    xor ebx, ebx
.fields:
    call nextint
    imul rcx, r14, 40
    add rcx, r15
    mov [rcx + rbx*8], rax
    inc rbx
    cmp rbx, 5
    jb .fields
    inc r14
    jmp .read
.render:
    xor r14d, r14d             ; y
.row:
    cmp r14, r12
    jae .finish
    xor ebx, ebx               ; x
.pixel:
    cmp rbx, r12
    jae .nextrow
    movsd xmm0, [infinity]      ; nearest depth
    mov qword [nearest], 0
    xor r8d, r8d
.sphere:
    cmp r8, r13
    jae .emit
    imul r9, r8, 40
    add r9, r15
    mov rax, rbx
    sub rax, [r9]
    imul rax, rax
    mov rcx, r14
    sub rcx, [r9 + 8]
    imul rcx, rcx
    add rax, rcx
    mov r10, [r9 + 24]
    imul r10, r10              ; radius squared
    mov r11, r10
    sub r11, rax               ; discriminant
    js .nextsphere
    cvtsi2sd xmm1, r11
    sqrtsd xmm1, xmm1
    cvtsi2sd xmm2, qword [r9 + 16]
    subsd xmm2, xmm1
    ucomisd xmm2, xmm0
    jae .nextsphere
    movsd xmm0, xmm2
    mov rax, r10
    add rax, r11
    imul rax, [r9 + 32]
    lea rcx, [r10*2]
    xor edx, edx
    div rcx
    mov [nearest], rax
.nextsphere:
    inc r8
    jmp .sphere
.emit:
    mov rax, [nearest]
    call printint
    inc rbx
    jmp .pixel
.nextrow:
    inc r14
    jmp .row
.finish:
    mov rdi, r15
    call free
    jmp .return
.error:
    mov eax, 1
    jmp .restore_error
.return:
    xor eax, eax
    add rsp, 8
    pop r15
    jmp .restore
.restore_error:
    add rsp, 8
    pop r15
    jmp .restore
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
