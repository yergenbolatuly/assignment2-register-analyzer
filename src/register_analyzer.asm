default rel

section .data
    value_a     dq  100
    value_b     dq  250
    value_c     dq  500
    byte_data   db  0x3A
    word_data   dw  0x1234
    numbers     dq  10, 20, 30, 40, 50
    bit_a       db  0x3C    ; 0011 1100
    bit_b       db  0x0F    ; 0000 1111


section .bss
    direct_result   resq 1
    indirect_result resq 1
    indexed_third   resq 1
    indexed_fourth  resq 1
    second_element  resq 1
    third_element   resq 1
    fifth_element   resq 1

    zero_result     resq 1
    borrow_result   resw 1
    overflow_result resb 1

    and_result      resb 1
    or_result       resb 1
    xor_result      resb 1
    not_result      resb 1

section .text
global main

main:
    push    rbp
    mov     rbp, rsp
    push    rbx

    mov     rax, [value_a]
    mov     rbx, [value_b]
    mov     rcx, [value_c]
    mov     al,  [byte_data]
    mov     dx,  [word_data]

    mov     rax, 0x123456789ABCDEF0
    mov     rbx, rax
    mov     rcx, rax
    mov     rdx, rax

    mov     al,  0x55
    mov     ax,  0x1122
    mov     eax, 0xAABBCCDD

    mov     bh,  0x55
    mov     cx,  0x1122
    mov     edx, 0xAABBCCDD

    mov     rax, rbx
    mov     rcx, 100
    mov     rdx, 0x1234

    mov     rax, [numbers]
    mov     [direct_result], rax

    lea     rbx, [numbers]
    mov     rax, [rbx]
    mov     [indirect_result], rax

    mov     rcx, 2
    mov     rax, [rbx + rcx*8]
    mov     [indexed_third], rax
    mov     rcx, 3 
    mov     rax, [rbx + rcx*8]
    mov     [indexed_fourth], rax

    mov     rax, [rbx + 8]
    mov     [second_element], rax
    mov     rcx, 1
    mov     rax, [rbx + rcx*8 + 8]
    mov     [third_element], rax
    mov     rax, [rbx + rcx*8 + 24]
    mov     [fifth_element], rax

    mov     rax, 25
    sub     rax, 25
    mov     [zero_result], rax

    mov     ax, 3
    sub     ax, 5
    mov     [borrow_result], ax

    mov     al, 127
    add     al, 1
    mov     [overflow_result], al

    mov     al, [bit_a]
    and     al, [bit_b]
    mov     [and_result], al

    mov     al, [bit_a]
    or      al, [bit_b]
    mov     [or_result], al

    mov     al, [bit_a]
    xor     al, [bit_b]
    mov     [xor_result], al

    mov     al, [bit_a]
    not     al
    mov     [not_result], al

    xor     eax, eax
    pop     rbx
    pop     rbp
    ret