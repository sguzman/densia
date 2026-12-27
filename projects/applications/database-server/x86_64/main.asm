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
    saved_present resq 64
    saved_values resq 64
    transaction resq 1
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
.loop:
    test r12, r12
    jz .done
    call nextint
    mov r13, rax               ; opcode
    call nextint
    mov r14, rax               ; key
    call nextint
    mov rbx, rax               ; value or upper bound
    cmp r13, 3
    jb .modify
    je .get
    cmp r13, 6
    jb .range
    je .begin
    cmp r13, 7
    je .commit
    ; rollback
    cmp qword [transaction], 0
    je .transaction_error
    lea rsi, [saved_present]
    lea rdi, [present]
    mov ecx, 128
    rep movsq
    mov qword [transaction], 0
    jmp .success
.begin:
    cmp qword [transaction], 0
    jne .transaction_error
    lea rsi, [present]
    lea rdi, [saved_present]
    mov ecx, 128
    rep movsq
    mov qword [transaction], 1
    jmp .success
.commit:
    cmp qword [transaction], 0
    je .transaction_error
    mov qword [transaction], 0
    jmp .success
.modify:
    cmp r13, 0
    jne .existing
    cmp qword [present + r14*8], 0
    jne .duplicate
    mov qword [present + r14*8], 1
    mov [values + r14*8], rbx
    jmp .success
.existing:
    cmp qword [present + r14*8], 0
    je .missing
    cmp r13, 1
    jne .delete
    mov [values + r14*8], rbx
    jmp .success
.delete:
    mov qword [present + r14*8], 0
    jmp .success
.get:
    cmp qword [present + r14*8], 0
    je .missing
    mov rbx, [values + r14*8]
    jmp .output_success
.range:
    mov r8, r13                ; operation
    xor r9d, r9d               ; result
.scan:
    cmp r14, rbx
    ja .range_done
    cmp qword [present + r14*8], 0
    je .skip
    cmp r8, 4
    jne .sum
    inc r9
    jmp .skip
.sum:
    add r9, [values + r14*8]
.skip:
    inc r14
    jmp .scan
.range_done:
    mov rbx, r9
    jmp .output_success
.success:
    xor ebx, ebx
.output_success:
    xor eax, eax
    jmp .emit
.missing:
    mov eax, 1
    xor ebx, ebx
    jmp .emit
.duplicate:
    mov eax, 2
    xor ebx, ebx
    jmp .emit
.transaction_error:
    mov eax, 3
    xor ebx, ebx
.emit:
    mov r13, rax
    call printint
    mov rax, rbx
    call printint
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
