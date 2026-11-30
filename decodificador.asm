; NASM x86-64 Linux

default rel

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    tam_entrada equ $ - msg_entrada
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    tam_saida equ $ - msg_saida
    nova_linha db 10
    digitos_hex db "0123456789ABCDEF"

    msg_erro_arquivo db "Erro ao abrir o arquivo.", 10
    tam_erro_arquivo equ $ - msg_erro_arquivo

    msg_erro_leitura db "Erro ao ler arquivo", 10
    tam_erro_leitura equ $ - msg_erro_leitura

    msg_erro_escrita db "Erro ao escrever", 10
    tam_erro_escrita equ $ - msg_erro_escrita
    
section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1
    buffer       resb 256
    bytes_utf8   resb 4

section .text

_start:
    ; solicitar e ler nome do arquivo de entrada
        
    ; mov rax, 1
    ; mov rdi, 1
    ; mov rsi, msg_entrada
    ; mov rdx, tam_entrada
    ; syscall
    lea rax, [msg_entrada]
    push rax
    call escreve_string
    add rsp, 8

    push qword 255
    lea rax, [nome_entrada]
    push rax
    call le_string
    add rsp, 16

    ; solicitar e ler nome do arquivo de saída

    lea rax, [msg_saida]
    push rax
    call escreve_string
    add rsp, 8

    push qword 255
    lea rax, [nome_saida]
    push rax
    call le_string
    add rsp, 16

    ; abrir arquivos usando abre_arquivo

    ; Os parâmetros são passados na ordem inversa da
    ; documentação devido à pilha!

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

.loop_leitura_utf8:

    ; loop de leitura byte a byte

    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16

    cmp rax, 0
    jle .finaliza

    mov al, [byte_arq]
    mov [bytes_utf8], al

    ; determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes

    movzx rax, byte [bytes_utf8]
    push qword rax
    call tamanho_utf8
    add rsp, 8
    mov r12, rax

    xor r13, r13

    call loop_leitura_bytes
    
    ; TODO: loop de leitura byte a byte
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    lea rax, [buffer_hex]
    push rax
    ; combinar bits para reconstruir o code point

    push r12
    push qword bytes_utf8
    call decodifica_utf8
    add rsp, 16
    mov [code_point], rax

    ; chamar gera_string_hexadecimal e grava_string_arquivo

    push qword buffer_hex
    push qword[code_point]
    call gera_string_hexadecimal
    add rsp, 16 
    lea rax, [buffer_hex]
    push rax
    push qword [descr_saida]
    call grava_string_arquivo
    add rsp, 16

    jmp .loop_leitura_utf8

.finaliza:

    ; fechar os arquivos e encerrar com sys_exit

    push qword [descr_entrada]
    call fecha_arquivo
    add rsp, 8

    push qword [descr_saida]
    call fecha_arquivo
    add rsp, 8

    jmp fim_programa

loop_leitura_bytes:

    inc r13
    cmp r13, r12
    jge .fim_loop_leitura_bytes

    push qword byte_arq
    push qword [descr_entrada]
    call le_byte_arquivo
    add rsp, 16
    mov al, [byte_arq]
    mov [bytes_utf8 + r13], al

    
    jmp loop_leitura_bytes

.fim_loop_leitura_bytes:
    ret

; rdi=endereço da var com o nome do arquivo
; rsi=modo_abertura
; return -> rax=descritor do arquivo
abre_arquivo:
    mov rdi, [rsp+8]
    mov rsi, [rsp+16]

    mov rax, 2
    mov rdx, 438
    syscall

    test rax, rax
    js .erro_arquivo

    ret

.erro_arquivo:
    mov rsi, msg_erro_arquivo
    mov rdx, tam_erro_arquivo
    jmp erro_handler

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
 
le_string:
    mov rsi, [rsp + 8]
    mov rdx, [rsp + 16]

    mov rax, 0
    mov rdi, 0
    ; mov rsi, buffer
    ; mov rdx, 255
    syscall

    cmp rax,0
    jl .erro_leitura
    cmp rax, 0
    je .fim_leitura

    cmp byte[rsi + rax -1],10
    jne .fim_leitura
    dec rax

.fim_leitura:
    mov byte [rsi + rax], 0
    ret

.erro_leitura:
    mov rsi, msg_erro_leitura
    mov rdx, tam_erro_leitura
    jmp erro_handler

escreve_string:
    mov rsi, [rsp+8]
    call _encontrar_tamanho

    mov rax, 1
    mov rdi, 1
    mov rdx, rcx ;; pega o tamanho que enconjtrou em encontar tamanho
    syscall

    cmp rax, 0
    jl .erro_escrita

    ret
    ; mov rax, 1
    ; mov rdi, 1
    ; mov rsi, nova_linha

.erro_escrita:
    mov rsi, msg_erro_escrita
    mov rdx, tam_erro_escrita
    jmp erro_handler
    
_encontrar_tamanho:
    xor rcx, rcx

.loop_tamanho:
    cmp byte [rsi + rcx] , 0
    je .fim_tamanho

    inc rcx
    jmp .loop_tamanho

.fim_tamanho:
    ret

tamanho_utf8:
    mov rcx, [rsp+8]
    and rcx, 10000000b
    cmp rcx, 00000000b
    je .tamanho_1_bytes
    mov rcx, [rsp+8]
    and rcx, 11100000b
    cmp rcx, 11000000b
    je .tamanho_2_bytes
    mov rcx, [rsp+8]
    and rcx, 11110000b
    cmp rcx, 11100000b
    je .tamanho_3_bytes

.tamanho_4_bytes:
    mov rax, 4
    jmp .fim_tamanho_utf8

.tamanho_3_bytes:
    mov rax, 3
    jmp .fim_tamanho_utf8

.tamanho_2_bytes:
    mov rax, 2
    jmp .fim_tamanho_utf8

.tamanho_1_bytes:
    mov rax, 1
    jmp .fim_tamanho_utf8

.fim_tamanho_utf8:
    ret

decodifica_utf8:
    mov rsi, [rsp+8]
    mov rcx, [rsp+16]
    movzx rax, byte [rsi]
    mov r8, 0

    cmp rcx, 1
    je .tamanho_1_bytes
    cmp rcx, 2
    je .tamanho_2_bytes
    cmp rcx, 3
    je .tamanho_3_bytes

.tamanho_4_bytes:
    and rax, 0x07
    jmp .loop_bytes

.tamanho_3_bytes:
    and rax, 0x0F
    jmp .loop_bytes

.tamanho_2_bytes:
    and rax, 0x1F
    jmp .loop_bytes

.tamanho_1_bytes:
    and rax, 0x7F
    jmp .loop_bytes

.loop_bytes:
    inc r8
    cmp rcx, r8
    jle .fim_decodifica_utf8

    shl rax, 6

    movzx rdx, byte [rsi+r8]
    and rdx, 00111111b
    or rax, rdx

    jmp .loop_bytes

.fim_decodifica_utf8:
    ret

; rax=valor do code point
; rdi=endereço do buffer
gera_string_hexadecimal:
    mov rax, [rsp+8]
    mov rdi, [rsp+16]
    mov byte [rdi], '0'
    mov byte [rdi + 1], 'x'
    add rdi, 2
    mov r8, 16
    mov rcx, 0 ;; quantidade de dígitos

.divide:
    mov rdx, 0
    div r8 ;; resto em rdx
    mov dl, [digitos_hex + rdx] ;; troca o resto pelo caractere
    push rdx
    inc rcx
    cmp rax, 0
    jne .divide

.desempilha:
    pop rdx
    mov [rdi], dl
    inc rdi
    dec rcx
    jnz .desempilha
    mov byte [rdi], 10
    mov byte [rdi + 1], 0
    ret

grava_string_arquivo:
    mov rsi, [rsp+16]
    call _encontrar_tamanho
    mov rsi, [rsp+16]
    mov rdi, [rsp+8]
    mov rdx, rcx
    mov rax, 1
    syscall
    ret

erro_handler:
    mov rax, 1
    mov rdi, 1
    syscall

    jmp fim_programa
    
fim_programa:
    mov rax, 60
    mov rdi, 0
    syscall
