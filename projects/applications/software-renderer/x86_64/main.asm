; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
%macro EDGE 4
    mov rax, [tri + %2*8]
    sub rax, [tri + %1*8]
    mov rcx, r9
    sub rcx, [tri + %1*8 + 8]
    sub rcx, [tri + %1*8 + 8]
    imul rax, rcx
    mov rdx, [tri + %2*8 + 8]
    sub rdx, [tri + %1*8 + 8]
    mov rcx, r8
    sub rcx, [tri + %1*8]
    sub rcx, [tri + %1*8]
    imul rdx, rcx
    sub rax, rdx
%endmacro
section .bss
    scratch resq 1
    tri resq 8
    depth resq 16384
    pixels resq 16384
    winding resq 1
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
    call nextint
    mov r13, rax               ; height
    call nextint
    mov r14, rax               ; triangles
    mov rbx, r12
    imul rbx, r13              ; pixel count
    lea rdi, [depth]
    mov rax, 65536
    mov rcx, rbx
    rep stosq
.triangle:
    test r14, r14
    jz .output
    xor ebx, ebx
.read:
    call nextint
    mov [tri + rbx*8], rax
    inc rbx
    cmp rbx, 8
    jb .read
    mov rax, [tri + 16]
    sub rax, [tri]
    mov rcx, [tri + 40]
    sub rcx, [tri + 8]
    imul rax, rcx
    mov rdx, [tri + 24]
    sub rdx, [tri + 8]
    mov rcx, [tri + 32]
    sub rcx, [tri]
    imul rdx, rcx
    sub rax, rdx
    jz .advance
    mov [winding], rax
    mov r9, 1                  ; doubled sample y
    xor r11d, r11d             ; pixel index
.row:
    mov rax, r13
    shl rax, 1
    cmp r9, rax
    jae .advance
    mov r8, 1
.column:
    mov rax, r12
    shl rax, 1
    cmp r8, rax
    jae .nextrow
    mov rax, [tri + 48]
    cmp rax, [depth + r11*8]
    jae .skip
    EDGE 0, 2, 0, 0
    cmp qword [winding], 0
    jl .negative
    test rax, rax
    js .skip
    EDGE 2, 4, 0, 0
    test rax, rax
    js .skip
    EDGE 4, 0, 0, 0
    test rax, rax
    js .skip
    jmp .paint
.negative:
    test rax, rax
    jg .skip
    EDGE 2, 4, 0, 0
    test rax, rax
    jg .skip
    EDGE 4, 0, 0, 0
    test rax, rax
    jg .skip
.paint:
    mov rax, [tri + 48]
    mov [depth + r11*8], rax
    mov rax, [tri + 56]
    mov [pixels + r11*8], rax
.skip:
    add r8, 2
    inc r11
    jmp .column
.nextrow:
    add r9, 2
    jmp .row
.advance:
    dec r14
    jmp .triangle
.output:
    xor rbx, rbx
    imul r12, r13
.print:
    cmp rbx, r12
    jae .done
    mov rax, [pixels + rbx*8]
    call printint
    inc rbx
    jmp .print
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
