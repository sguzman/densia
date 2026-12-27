; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, getchar
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    shapes db 0,1,2,3, 0,1,4,5, 0,1,2,5, 1,2,4,5, 0,1,5,6, 0,4,5,6, 2,4,5,6
section .bss
    scratch resq 1
    board resq 20
    cells resb 4
    rotated resb 4
    locked resq 1
    cleared resq 1
    top resq 1
    candidate resq 1
    cellindex resq 1
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    call nextint
    mov r14, rax               ; pieces remaining
.piece:
    test r14, r14
    jz .output
.kind:
    call getchar
    cmp eax, 32
    jle .kind
    mov ecx, 0
    cmp al, 'I'
    je .shape
    inc ecx
    cmp al, 'O'
    je .shape
    inc ecx
    cmp al, 'T'
    je .shape
    inc ecx
    cmp al, 'S'
    je .shape
    inc ecx
    cmp al, 'Z'
    je .shape
    inc ecx
    cmp al, 'J'
    je .shape
    mov ecx, 6
.shape:
    lea rsi, [shapes + rcx*4]
    lea rdi, [cells]
    mov ecx, 4
    rep movsb
    mov ebx, 3                  ; x
    xor r13d, r13d              ; y
    lea rdi, [cells]
    mov esi, ebx
    mov edx, r13d
    call fits
    test eax, eax
    jz .topout
.firstcommand:
    call getchar
    cmp eax, 32
    jle .firstcommand
    jmp .apply
.command:
    call getchar
    cmp eax, 32
    jg .apply
    jmp .drop
.apply:
    cmp al, 'L'
    je .left
    cmp al, 'R'
    je .right
    cmp al, 'C'
    jne .command
    ; Find bounding-box height, then rotate each cell clockwise.
    xor ecx, ecx
    xor r8d, r8d
.height:
    movzx eax, byte [cells + rcx]
    shr eax, 2
    cmp eax, r8d
    cmova r8d, eax
    inc ecx
    cmp ecx, 4
    jb .height
    xor ecx, ecx
.rotate:
    movzx eax, byte [cells + rcx]
    mov edx, eax
    and edx, 3                  ; x
    shr eax, 2                  ; y
    mov r9d, r8d
    sub r9d, eax
    shl edx, 2
    add r9d, edx
    mov [rotated + rcx], r9b
    inc ecx
    cmp ecx, 4
    jb .rotate
    lea rdi, [rotated]
    mov esi, ebx
    mov edx, r13d
    call fits
    test eax, eax
    jz .command
    mov eax, [rotated]
    mov [cells], eax
    jmp .command
.left:
    lea esi, [rbx - 1]
    jmp .horizontal
.right:
    lea esi, [rbx + 1]
.horizontal:
    mov [candidate], rsi
    lea rdi, [cells]
    mov edx, r13d
    call fits
    test eax, eax
    jz .command
    mov rbx, [candidate]
    jmp .command
.drop:
    lea rdi, [cells]
    mov esi, ebx
    lea edx, [r13 + 1]
    call fits
    test eax, eax
    jz .lock
    inc r13
    jmp .drop
.lock:
    xor ecx, ecx
.lockcell:
    movzx eax, byte [cells + rcx]
    mov edx, eax
    and edx, 3
    shr eax, 2
    add eax, r13d
    add edx, ebx
    mov r8d, 1
    mov ecx, edx
    shl r8d, cl
    or [board + rax*8], r8
    ; Loop index is kept separately from the shift count.
    inc qword [cellindex]
    mov rcx, [cellindex]
    cmp rcx, 4
    jb .lockcell
    mov qword [cellindex], 0
    inc qword [locked]
    ; Compact nonfull rows toward the bottom.
    mov r8, 19
    mov r9, 19
.compact:
    test r8, r8
    js .clear
    mov rax, [board + r8*8]
    cmp rax, 1023
    je .full
    mov [board + r9*8], rax
    dec r9
    jmp .rowdone
.full:
    inc qword [cleared]
.rowdone:
    dec r8
    jmp .compact
.clear:
    test r9, r9
    js .nextpiece
    mov qword [board + r9*8], 0
    dec r9
    jmp .clear
.nextpiece:
    dec r14
    jmp .piece
.topout:
    mov qword [top], 1
.output:
    mov rax, [locked]
    call printint
    mov rax, [cleared]
    call printint
    mov rax, [top]
    call printint
    xor ebx, ebx
.printboard:
    mov rax, [board + rbx*8]
    call printint
    inc rbx
    cmp rbx, 20
    jb .printboard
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
; Check four packed cells at (esi, edx), returning 1 if they fit.
fits:
    xor ecx, ecx
.loop:
    movzx eax, byte [rdi + rcx]
    mov r8d, eax
    and r8d, 3
    add r8d, esi
    cmp r8d, 10
    jae .no
    shr eax, 2
    add eax, edx
    cmp eax, 20
    jae .no
    mov r9, [board + rax*8]
    bt r9, r8
    jc .no
    inc ecx
    cmp ecx, 4
    jb .loop
    mov eax, 1
    ret
.no:
    xor eax, eax
    ret
