; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    width resq 1
    cells resq 1
    turns resq 1
    gold resq 1
    enemyhp resq 1
    commands resq 1
    grid resq 1024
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
    imul rax, r12
    mov [cells], rax
    call nextint
    mov [commands], rax
    call nextint
    mov r13, rax               ; player position
    call nextint
    mov r14, rax               ; player hp
    call nextint
    mov rbx, rax               ; enemy position
    call nextint
    mov [enemyhp], rax
    mov [width], r12
    xor r12d, r12d
.read:
    cmp r12, [cells]
    jae .turn
    call nextint
    mov [grid + r12*8], rax
    inc r12
    jmp .read
.turn:
    test r14, r14
    jz .output
    cmp qword [commands], 0
    je .output
    call nextint
    mov r8, r13
    cmp rax, 1
    jne .east
    sub r8, [width]
    jmp .move
.east:
    cmp rax, 2
    jne .south
    inc r8
    jmp .move
.south:
    cmp rax, 3
    jne .west
    add r8, [width]
    jmp .move
.west:
    cmp rax, 4
    jne .enemy
    dec r8
.move:
    cmp qword [grid + r8*8], -1
    je .enemy
    cmp qword [enemyhp], 0
    je .enter
    cmp r8, rbx
    jne .enter
    sub qword [enemyhp], 2
    jg .enemy
    mov qword [enemyhp], 0
    inc qword [gold]
    jmp .enemy
.enter:
    mov r13, r8
    cmp qword [grid + r13*8], 1
    jne .treasure
    add r14, 3
    cmp r14, 10
    jle .pickup
    mov r14, 10
    jmp .pickup
.treasure:
    cmp qword [grid + r13*8], 2
    jne .enemy
    add qword [gold], 5
.pickup:
    mov qword [grid + r13*8], 0
.enemy:
    cmp qword [enemyhp], 0
    je .endturn
    ; Compare player and enemy columns and rows.
    mov rax, r13
    xor edx, edx
    div qword [width]
    mov r9, rax                ; player row
    mov r8, rdx                ; player column
    mov rax, rbx
    xor edx, edx
    div qword [width]
    sub r9, rax                ; dy
    sub r8, rdx                ; dx
    mov rax, r8
    neg rax
    cmovl rax, r8
    mov rcx, r9
    neg rcx
    cmovl rcx, r9
    add rax, rcx
    cmp rax, 1
    jne .chase
    dec r14
    jmp .endturn
.chase:
    test r8, r8
    jz .vertical
    mov rax, rbx
    test r8, r8
    js .left
    inc rax
    jmp .tryhorizontal
.left:
    dec rax
.tryhorizontal:
    cmp qword [grid + rax*8], -1
    je .vertical
    mov rbx, rax
    jmp .endturn
.vertical:
    test r9, r9
    jz .endturn
    mov rax, rbx
    js .up
    add rax, [width]
    jmp .tryvertical
.up:
    sub rax, [width]
.tryvertical:
    cmp qword [grid + rax*8], -1
    je .endturn
    mov rbx, rax
.endturn:
    inc qword [turns]
    dec qword [commands]
    jmp .turn
.output:
    mov rax, [turns]
    call printint
    mov rax, r14
    call printint
    mov rax, [gold]
    call printint
    mov rax, r13
    call printint
    mov rax, rbx
    call printint
    mov rax, [enemyhp]
    call printint
    xor r12d, r12d
.printgrid:
    cmp r12, [cells]
    jae .done
    mov rax, [grid + r12*8]
    call printint
    inc r12
    jmp .printgrid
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
