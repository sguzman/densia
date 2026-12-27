; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, getline, stdin, calloc, malloc, free, strtol, exit
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
section .bss
    scratch resq 1
    line resq 1
    capacity resq 1
    cursor resq 1
    nodes resq 1
    nodecur resq 1
    allocations resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
.line:
    lea rdi, [line]
    lea rsi, [capacity]
    mov rdx, [stdin]
    call getline
    test rax, rax
    js .done
    lea rdi, [rax + 1]
    mov esi, 32
    call calloc
    test rax, rax
    jz fatal
    mov [nodes], rax
    mov [nodecur], rax
    mov rax, [line]
    mov [cursor], rax
    call peek
    test eax, eax
    jz .release
    call parse_node
    mov rdi, rax
    xor esi, esi
    call evaluate
    call printint
.release:
    mov rdi, [nodes]
    call free
.freeall:
    mov r12, [allocations]
    test r12, r12
    jz .line
    mov rax, [r12]
    mov [allocations], rax
    mov rdi, r12
    call free
    jmp .freeall
.done:
    mov rdi, [line]
    call free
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
; Skip whitespace and return the next character without consuming it.
peek:
    mov rdx, [cursor]
.skip:
    movzx eax, byte [rdx]
    test eax, eax
    jz .found
    cmp eax, 32
    ja .found
    inc rdx
    jmp .skip
.found:
    mov [cursor], rdx
    ret

; Nodes contain type, value, length/first child, and next sibling.
parse_node:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call peek
    mov r12, [nodecur]
    add qword [nodecur], 32
    cmp eax, '('
    je .list
    mov rbx, [cursor]           ; atom start
    mov r14, rbx
.scan:
    movzx eax, byte [r14]
    cmp eax, 32
    jbe .atom
    cmp eax, '('
    je .atom
    cmp eax, ')'
    je .atom
    inc r14
    jmp .scan
.atom:
    mov [cursor], r14
    sub r14, rbx               ; atom length
    movzx eax, byte [rbx]
    cmp eax, '-'
    jne .digit
    cmp r14, 1
    jbe .symbol
    movzx eax, byte [rbx + 1]
.digit:
    cmp eax, '0'
    jb .symbol
    cmp eax, '9'
    ja .symbol
    mov rdi, rbx
    xor esi, esi
    mov edx, 10
    call strtol
    mov [r12 + 8], rax
    jmp .result
.symbol:
    mov qword [r12], 1
    mov [r12 + 8], rbx
    mov [r12 + 16], r14
    jmp .result
.list:
    mov qword [r12], 2
    inc qword [cursor]
    xor ebx, ebx               ; previous child
.children:
    call peek
    cmp eax, ')'
    je .close
    call parse_node
    test rbx, rbx
    jnz .link
    mov [r12 + 16], rax
    jmp .linked
.link:
    mov [rbx + 24], rax
.linked:
    mov rbx, rax
    jmp .children
.close:
    inc qword [cursor]
.result:
    mov rax, r12
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; Allocate a value or environment and link it into the per-line cleanup list.
allocate:
    sub rsp, 8
    add rdi, 8
    call malloc
    add rsp, 8
    test rax, rax
    jz fatal
    mov rcx, [allocations]
    mov [rax], rcx
    mov [allocations], rax
    add rax, 8
    ret
fatal:
    and rsp, -16
    mov edi, 1
    call exit

; Bind a name to a tagged value in a lexical environment.
bind_env:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi               ; name node
    mov r13, rsi               ; value
    mov r14, rdx               ; type
    mov rbx, rcx               ; parent
    mov edi, 32
    call allocate
    mov [rax], r12
    mov [rax + 8], r13
    mov [rax + 16], r14
    mov [rax + 24], rbx
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret

; Compare symbol nodes, returning 1 for equal names.
same:
    mov rcx, [rdi + 16]
    cmp rcx, [rsi + 16]
    jne .no
    mov rdi, [rdi + 8]
    mov rsi, [rsi + 8]
    xor edx, edx
.loop:
    cmp rdx, rcx
    jae .yes
    mov al, [rdi + rdx]
    cmp al, [rsi + rdx]
    jne .no
    inc rdx
    jmp .loop
.yes:
    mov eax, 1
    ret
.no:
    xor eax, eax
    ret

; Evaluate a node in an environment. Return value in rax and type in edx.
evaluate:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    mov r12, rdi
    mov r13, rsi
    mov rax, [r12]
    test rax, rax
    jz .integer
    cmp rax, 1
    je .lookup
    mov rbx, [r12 + 16]        ; operator node
    mov rax, [rbx + 8]
    movzx eax, byte [rax]
    mov rbx, [rbx + 24]        ; first argument
    cmp eax, 'i'
    je .if
    cmp eax, 'l'
    je .let
    cmp eax, 'f'
    je .fn
    cmp eax, 'c'
    je .call
    ; Binary arithmetic and comparisons.
    mov rdi, rbx
    mov rsi, r13
    call evaluate
    mov r14, rax
    mov rdi, [rbx + 24]
    mov rsi, r13
    call evaluate
    mov rcx, rax
    mov rax, r14
    mov rdx, [r12 + 16]
    mov rdx, [rdx + 8]
    movzx edx, byte [rdx]
    cmp edx, '+'
    je .add
    cmp edx, '-'
    je .subtract
    cmp edx, '*'
    je .multiply
    cmp edx, '<'
    je .less
    cmp rax, rcx
    sete al
    movzx eax, al
    jmp .number
.add:
    add rax, rcx
    jmp .number
.subtract:
    sub rax, rcx
    jmp .number
.multiply:
    imul rax, rcx
    jmp .number
.less:
    cmp rax, rcx
    setl al
    movzx eax, al
.number:
    xor edx, edx
    jmp .result
.integer:
    mov rax, [r12 + 8]
    jmp .number
.lookup:
    mov r14, r13
.search:
    test r14, r14
    jz fatal
    mov rdi, r12
    mov rsi, [r14]
    call same
    test eax, eax
    jnz .found
    mov r14, [r14 + 24]
    jmp .search
.found:
    mov rax, [r14 + 8]
    mov rdx, [r14 + 16]
    jmp .result
.if:
    mov rdi, rbx
    mov rsi, r13
    call evaluate
    mov rbx, [rbx + 24]
    test rax, rax
    jnz .branch
    mov rbx, [rbx + 24]
.branch:
    mov rdi, rbx
    mov rsi, r13
    call evaluate
    jmp .result
.let:
    mov rdi, [rbx + 24]
    mov rsi, r13
    call evaluate
    mov rsi, rax
    mov rdi, rbx
    mov rcx, r13
    call bind_env
    mov rsi, rax
    mov rdi, [rbx + 24]
    mov rdi, [rdi + 24]
    call evaluate
    jmp .result
.fn:
    mov edi, 24
    call allocate
    mov [rax], rbx
    mov rcx, [rbx + 24]
    mov [rax + 8], rcx
    mov [rax + 16], r13
    mov edx, 1
    jmp .result
.call:
    mov rdi, rbx
    mov rsi, r13
    call evaluate
    mov r14, rax               ; closure
    mov rdi, [rbx + 24]
    mov rsi, r13
    call evaluate
    mov rsi, rax
    mov rdi, [r14]
    mov rcx, [r14 + 16]
    call bind_env
    mov rsi, rax
    mov rdi, [r14 + 8]
    call evaluate
.result:
    pop r14
    pop r13
    pop r12
    pop rbx
    pop rbp
    ret
