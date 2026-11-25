
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    tam_entrada equ $ - msg_entrada
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    tam_saida equ $ - msg_saida

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1
    buffer       resb 256

section .text

_start:
    ; TODO: solicitar e ler nome do arquivo de entrada
        ; printar msg_entrada
        ; chamar função de ler string
        
    mov rax, 1
    mov rdi, 1
    mov rsi, msg_entrada
    mov rdx, tam_entrada
    syscall

    call _ler_string

    lea rdi, [nome_entrada]
    push rdi
    push rsi
    push buffer
    call _copiar_buffer
    add rsp, 32

    ;; A parte abaixo é só pra testar
    ; lea rsi, [nome_entrada]
    ; call _copiar_para_buffer
    ; call _escrever_string

    ; TODO: solicitar e ler nome do arquivo de saída
        ; printar msg_saida
        ; chamar função de ler string

    mov rax, 1
    mov rdi, 1
    mov rsi, msg_saida
    mov rdx, tam_saida
    syscall

    call _ler_string

    push rax
    lea rdi, [nome_saida]
    push rdi
    push rsi
    push buffer


    call _copiar_buffer

    ;; A parte abaixo é só pra testar
    ; lea rsi, [nome_saida]
    ; call _copiar_para_buffer
    ; call _escrever_string


    ; TODO: abrir arquivos usando abre_arquivo
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit
    jmp fim_programa


_ler_string:
    mov rax, 0
    mov rdi, 0
    mov rsi, buffer
    mov rdx, 255
    syscall

    mov byte [buffer + rax], 0
    ret

_escrever_string:
    mov rsi, buffer
    call _encontrar_tamanho

    mov rax, 1
    mov rdi, 1
    mov rsi, buffer
    mov rdx, rcx
    syscall

    ret

_encontrar_tamanho:
    xor rcx, rcx


.loop_tamanho:
    cmp byte [rsi + rcx] , 0
    je .fim_tamanho

    inc rcx
    jmp .loop_tamanho

.fim_tamanho:
    ret

_copiar_buffer:
    ;; Falta passar ainda o rax
    mov rax, [rsp + 8]
    mov buffer, rax
    ; pop buffer
    mov rsi, [rsp + 16]
    ; pop rsi
    mov rdi, [rsp + 24]
    ; pop rdi
    mov rax, [rsp + 32]
    ; pop rax

    
    cld
    lea rsi, [buffer]
    inc rax
    mov rcx, rax
    rep movsb
    ret

_copiar_para_buffer:
    pop rdi
    cld
    call _encontrar_tamanho
    inc rcx

    lea rdi, [buffer]

    rep movsb
    ret