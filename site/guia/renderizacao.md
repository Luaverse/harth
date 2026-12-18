# Renderização

## Buffer: a tela como grade de células

Tudo que aparece na tela é um `Buffer`: `w` colunas × `h` linhas de células
`{ ch, style }`.

```lua
local buffer = harth.buffer
local b = buffer.new(20, 5)
b:set(1, 1, "olá", harth.style.none)   -- 1-based, recorta nas bordas
b:fill(1, 3, 20, 1, "-", harth.style.none)
print(b:text())                        -- dump em texto puro
```

Caracteres largos (CJK, emoji) ocupam **duas células**: a primeira guarda o
caractere, a segunda fica como continuação (`ch = ""`). Toda a matemática de
colunas passa por `harth.width` - por isso acentos, CJK e emojis não
desalinham.

## Diff de frames

O programa guarda o último frame desenhado e manda para o terminal apenas a
diferença:

```lua
local out = harth.render.diff(old_buffer, new_buffer)
-- só os movimentos de cursor e caracteres que mudaram
```

Se nada mudou, `diff` devolve `""` e nada é escrito. Linhas iguais são
puladas inteiras; dentro de uma linha só os trechos alterados são
reescritos, com os escapes SGR mínimos.

Duas regras do contrato:

- a `view` precisa devolver um Buffer **novo** a cada frame (o programa
  guarda o anterior para diffar; um buffer reciclado congelaria a tela);
- quando o buffer encolhe, o diff não basta - o programa limpa a tela e
  repinta tudo.

## Tela alternativa

Ao começar, o programa entra na tela alternativa e esconde o cursor; ao
sair, restaura tudo. O seu app nunca precisa lidar com isso diretamente.
