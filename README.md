# Decodificador UTF-8 em Assembly

Programa em Assembly x86-64 (NASM, Linux) que lê um arquivo de texto em UTF-8 e grava, em outro arquivo, o code point Unicode de cada caractere em hexadecimal, um por linha.

Trabalho da disciplina MAC0216 – Técnicas de Programação I (IME-USP), com o Prof. Dr. Helder Oliveira.

## Exemplo

Entrada (`testes/teste4_misto.txt`):

```
Café com pão! ☕
```

Saída:

```
0x43
0x61
0x66
0xE9
...
0x2615
0xA
```

A quebra de linha no fim do arquivo também é um caractere, por isso a última linha é `0xA`.

## Requisitos

- Linux x86-64
- [NASM](https://www.nasm.us/)
- `ld` (pacote binutils)
- `make`

No Ubuntu/Debian:

```bash
sudo apt install nasm binutils make
```

## Compilação e execução

```bash
make        # gera o executável ./decodificador
make run    # executa o programa
make clean  # remove o .o e o executável
```

## Uso

O programa pede o nome do arquivo de entrada e o do arquivo de saída:

```
$ ./decodificador
Digite o nome do arquivo de entrada: testes/teste2_multibyte.txt
Digite o nome do arquivo de saída: saida.txt
```

O arquivo de saída é criado se não existir e sobrescrito se já existir.

## Como funciona

No UTF-8, cada caractere ocupa de 1 a 4 bytes, e o primeiro byte indica quantos:

| Primeiro byte | Bytes | Bits úteis |
|---|---|---|
| `0xxxxxxx` | 1 | 7 |
| `110xxxxx` | 2 | 5 + 6 |
| `1110xxxx` | 3 | 4 + 6 + 6 |
| `11110xxx` | 4 | 3 + 6 + 6 + 6 |

Os bytes seguintes têm sempre o formato `10xxxxxx`.

Para cada caractere, o programa:

1. Lê o primeiro byte e descobre o tamanho comparando os bits iniciais com máscaras.
2. Lê os bytes restantes.
3. Monta o code point: aplica a máscara do primeiro byte (`0x7F`, `0x1F`, `0x0F` ou `0x07`) e, para cada byte de continuação, desloca 6 bits para a esquerda e junta os 6 bits úteis do byte (`and 0x3F`).
4. Converte o code point para hexadecimal com divisões sucessivas por 16, usando a pilha para colocar os dígitos na ordem certa.
5. Grava a linha `0x...` no arquivo de saída e repete até o fim do arquivo.

Exemplo com `é` (bytes `C3 A9`):

```
C3 = 110 00011  →  00011
A9 = 10 101001  →  101001
code point = 00011 101001 = 0xE9
```

## Implementação

O programa usa só syscalls do Linux (`read`, `write`, `open`, `close`, `exit`), sem libc. Todas as funções recebem os parâmetros pela pilha.

| Função | O que faz |
|---|---|
| `le_string` / `escreve_string` | Lê um nome do teclado / escreve uma mensagem na tela |
| `_encontrar_tamanho` | Calcula o tamanho de uma string terminada em 0 |
| `abre_arquivo` / `fecha_arquivo` | Abre e fecha arquivos |
| `le_byte_arquivo` | Lê um byte do arquivo de entrada |
| `tamanho_utf8` | Descobre quantos bytes tem o caractere |
| `decodifica_utf8` | Monta o code point a partir dos bytes |
| `gera_string_hexadecimal` | Converte o code point em texto `0x...` |
| `grava_string_arquivo` | Escreve a linha no arquivo de saída |

## Tratamento de erros

Quando uma operação falha, o programa mostra uma mensagem e encerra:

| Situação | Mensagem |
|---|---|
| Arquivo não existe ou não pode ser aberto | `Erro ao abrir o arquivo.` |
| Falha na leitura do nome digitado | `Erro ao ler arquivo` |
| Falha ao escrever na tela | `Erro ao escrever` |

## Testes

A pasta `testes/` tem os arquivos de entrada, e `saidas_esperadas/` tem a saída correta de cada um:

| Teste | Conteúdo |
|---|---|
| `teste1_ascii` | Só caracteres ASCII |
| `teste2_multibyte` | Caracteres de 2, 3 e 4 bytes |
| `teste3_misto`, `teste4_misto` | Texto com acentos e emojis |
| `teste5_idiomas` | Português, chinês e árabe |
| `teste6_simbolos` | Símbolos como R$, —, ½, ♥ e ★ |
| `teste7_emoji` | Emojis e texto |
| `teste8_variedade` | Mistura de tudo |

Para conferir um teste, gere a saída com o programa e compare:

```bash
diff saida.txt saidas_esperadas/teste2_multibyte_saida.txt
```

Se o `diff` não mostrar nada, a saída está correta.

## Estrutura do repositório

```
.
├── decodificador.asm     # código-fonte
├── Makefile
├── testes/               # arquivos de entrada
└── saidas_esperadas/     # saídas corretas
```

## Equipe

| Integrante | Parte |
|---|---|
| Eduardo Arruda | Leitura do teclado e escrita na tela |
| Lucas Lima | Gerenciamento de arquivos e Makefile |
| Leonardo Lima | Decodificação UTF-8 |
| Cristhian Damasceno | Conversão para hexadecimal e gravação no arquivo |