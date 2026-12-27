; NASM ELF64, System V AMD64 ABI
default rel
global main
extern scanf, printf, socket, htons, connect, sprintf, write, read, close
section .rodata
    fmt_in db "%ld", 0
    fmt_out db "%ld", 10, 0
    url_fmt db "http://127.0.0.1:%u/%1023s", 0
    request_fmt db "GET /%s HTTP/1.0", 13, 10, "Host: 127.0.0.1", 13, 10, "Connection: close", 13, 10, 13, 10, 0
section .bss
    scratch resq 1
    port resd 1
    path resb 1024
    request resb 1200
    address resb 16
    buffer resb 4096
section .text
main:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    lea rdi, [url_fmt]
    lea rsi, [port]
    lea rdx, [path]
    xor eax, eax
    call scanf
    cmp eax, 2
    jne .fail
    mov edi, 2                 ; AF_INET
    mov esi, 1                 ; SOCK_STREAM
    xor edx, edx
    call socket
    test eax, eax
    js .fail
    mov r12d, eax
    mov edi, [port]
    call htons
    mov word [address], 2
    mov [address + 2], ax
    mov dword [address + 4], 0x0100007f
    mov edi, r12d
    lea rsi, [address]
    mov edx, 16
    call connect
    test eax, eax
    js .closefail
    lea rdi, [request]
    lea rsi, [request_fmt]
    lea rdx, [path]
    xor eax, eax
    call sprintf
    mov edx, eax
    mov edi, r12d
    lea rsi, [request]
    call write
    test eax, eax
    js .closefail
    xor r13d, r13d             ; body bytes
    xor r14d, r14d             ; header complete
    xor ebx, ebx               ; rolling delimiter
.read:
    mov edi, r12d
    lea rsi, [buffer]
    mov edx, 4096
    call read
    test rax, rax
    js .closefail
    jz .done
    xor ecx, ecx
.scan:
    cmp rcx, rax
    jae .read
    movzx edx, byte [buffer + rcx]
    inc rcx
    test r14d, r14d
    jnz .body
    shl ebx, 8
    or ebx, edx
    cmp ebx, 0x0d0a0d0a
    jne .scan
    mov r14d, 1
    jmp .scan
.body:
    inc r13
    jmp .scan
.done:
    mov edi, r12d
    call close
    mov rax, r13
    call printint
    jmp .return
.closefail:
    mov edi, r12d
    call close
.fail:
    mov r14d, 1
    jmp .return_error
.return_error:
    mov eax, 1
    jmp .restore
.return:
    xor eax, eax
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
