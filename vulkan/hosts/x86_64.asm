default rel
global main
extern vkbench_init, vkbench_count, vkbench_begin, vkbench_step, vkbench_finish
section .text
main:
    push rbp
    mov rbp, rsp
    push r12
    push r13
    call vkbench_init wrt ..plt
    call vkbench_count wrt ..plt
    mov r12d, eax
    xor r13d, r13d
    call vkbench_begin wrt ..plt
.loop:
    cmp r13d, r12d
    jge .done
    call vkbench_step wrt ..plt
    inc r13d
    jmp .loop
.done:
    call vkbench_finish wrt ..plt
    pop r13
    pop r12
    pop rbp
    ret
section .note.GNU-stack noalloc noexec nowrite progbits
