default rel

section .data
    value_a     dq  100
    value_b     dq  250
    value_c     dq  500
    byte_data   db  0x3A
    word_data   dw  0x1234
    numbers     dq  10, 20, 30, 40, 50 ; array with 5 element where each element is 8 byte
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

    mov     rax, [value_a]  ; rax = 100
    mov     rbx, [value_b]  ; rbx = 250
    mov     rcx, [value_c]  ; rcx = 500
    mov     al,  [byte_data]    ; al = 0x3A
    mov     dx,  [word_data]    ; dx = 0x1234

    mov     rax, 0x123456789ABCDEF0 ; test value, all 8 bytes are different
    mov     rbx, rax    ; copy it to rbx
    mov     rcx, rax    ; copy it to rcx
    mov     rdx, rax    ; copy it to rdx

    mov     al,  0x55   ; only the lowest byte changes: rax = 0x123456789ABCDE55
    mov     ax,  0x1122 ; only the low 16 bits change: rax = 0x123456789ABC1122
    mov     eax, 0xAABBCCDD ; upper 32 bits become 0: rax = 0x00000000AABBCCDD

    mov     bh,  0x55   ; only bits 8-15 change: rbx = 0x123456789ABC55F0
    mov     cx,  0x1122 ; only the low 16 bits change: rcx = 0x123456789ABC1122
    mov     edx, 0xAABBCCDD ; upper 32 bits become 0: rdx = 0x00000000AABBCCDD

    mov     rax, rbx    ; register to register
    mov     rcx, 100    ; decimal number to register
    mov     rdx, 0x1234 ; hex number to register

    mov     rax, [numbers]  ; rax = numbers[0] = 10
    mov     [direct_result], rax

    lea     rbx, [numbers]  ; rbx = address of numbers, not the value
    mov     rax, [rbx]  ; read the value at this address, rax = 10
    mov     [indirect_result], rax

    mov     rcx, 2
    mov     rax, [rbx + rcx*8]  ; rax = numbers[2] = 30, 8 = element size
    mov     [indexed_third], rax
    mov     rcx, 3
    mov     rax, [rbx + rcx*8]  ; rax = numbers[3] = 40
    mov     [indexed_fourth], rax

    mov     rax, [rbx + 8]  ; skip 8 bytes, rax = numbers[1] = 20
    mov     [second_element], rax
    mov     rcx, 1
    mov     rax, [rbx + rcx*8 + 8]  ; 1 * 8 + 8 = 16, rax = numbers[2] = 30
    mov     [third_element], rax
    mov     rax, [rbx + rcx*8 + 24] ; 1 * 8 + 24 = 32, rax = numbers[4] = 50
    mov     [fifth_element], rax

    mov     rax, 25
    sub     rax, 25 ; 25 - 25 = 0, ZF = 1
    mov     [zero_result], rax

    mov     ax, 3
    sub     ax, 5   ; 3 - 5 = -2, CF = 1, SF = 1
    mov     [borrow_result], ax

    mov     al, 127
    add     al, 1   ; 127 + 1 = 0x80, OF = 1, SF = 1, CF = 0
    mov     [overflow_result], al

    mov     al, [bit_a]
    and     al, [bit_b] ; 1 only if both bits are 1, al = 0x0C
    mov     [and_result], al

    mov     al, [bit_a]
    or      al, [bit_b] ; 1 if at least one bit is 1, al = 0x3F
    mov     [or_result], al

    mov     al, [bit_a]
    xor     al, [bit_b]	; 1 if bits are different, al = 0x33
    mov     [xor_result], al

    mov     al, [bit_a]
    not     al	; flip all bits, al = 0xC3
    mov     [not_result], al

    xor     eax, eax
    pop     rbx
    pop     rbp
    ret