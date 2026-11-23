; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text

_start:
    ; Os parâmetros são passados na ordem inversa da
    ; documentação devido à pilha!

    ; TODO: solicitar e ler nome do arquivo de entrada
    ; TODO: solicitar e ler nome do arquivo de saída

    push qword 0
    push qword nome_entrada
    call abre_arquivo
    add rsp, 16

    mov [descr_entrada], rax

    push qword 577
    push qword nome_saida
    call abre_arquivo
    add rsp, 16

    mov [descr_saida], rax
    
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo

    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8

    push qword [descr_saida]
    call fecha_arquivo
    add rsp, 8

    jmp fim_programa

; rdi=endereço da var com o nome do arquivo
; rsi=modo_abertura
; return -> rax=descritor do arquivo
abre_arquivo:
    mov rdi, [rsp+8]
    mov rsi, [rsp+16]

    mov rax, 2
    mov rdx, 438
    syscall

    ret

; rdi=descritor do arquivo
; rsi=endreço da var que armazena o byte
; return -> rax=qntd de bytes lidos
le_byte_arquivo:
    mov rdi, [rsp+8]
    mov rsi, [rsp+16]

    mov rax, 0
    mov rdx, 1
    syscall

    ret

; rdi=descritor do arquivo
fecha_arquivo:
    mov rdi, [rsp+8]
    
    mov rax, 3
    syscall

    ret

fim_programa:
    mov rax, 60
    mov rdi, 0
    syscall
