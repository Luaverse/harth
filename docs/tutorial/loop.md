# O loop Elm

Um app harth é um trio de funções:

- `init()` devolve o **model** (o estado do app, uma tabela qualquer) e,
  opcionalmente, um **comando**;
- `update(msg, model)` recebe uma **mensagem** e devolve o novo model (e
  talvez um comando);
- `view(model, size)` devolve um **Buffer** - a tela.

O harth não impõe um formato de model: é a sua tabela. O que ele impõe é o
fluxo: **toda mudança de estado passa pelo update**, e todo efeito colateral
entra como **comando**.

## Mensagens e comandos

Mensagens são tabelas. As do núcleo têm `type`:

```lua
{ type = "key", name = "j" }   -- tecla
{ type = "resize", w = 80, h = 24 }
{ type = "quit" }
```

Comandos são efeitos que o loop executa: `harth.cmd.quit()` encerra,
`harth.cmd.every(ms, fn)` agenda mensagens periódicas, `harth.cmd.run(fn)`
roda uma função e entrega o retorno como mensagem. Você vai usar `every` no
capítulo do tempo.

## O modelo do Snake

```lua
function app.init()
  return {
    gw = 20, gh = 10,          -- tamanho do tabuleiro (células)
    dir = { x = 1, y = 0 },    -- direção atual
    pending = nil,            -- direção pedida pelo jogador
    snake = { { x = 10, y = 5 }, { x = 9, y = 5 }, { x = 8, y = 5 } },
    food = { x = 15, y = 5 },
    score = 0,
  }
end
```

A cabeça é o primeiro elemento da lista; cada segmento é `{x, y}`.

Dois campos merecem atenção:

- `dir` é o que a cobra **está** fazendo; `pending` é o que o jogador
  **pediu**. Separar os dois evita que dois taps rápidos entre um tick e
  outro façam a cobra se morder.
- `gw`/`gh` ficam no model (e não só na view) porque o update precisa deles
  para detectar parede.

## Redimensionamento

Quando o terminal muda de tamanho - inclusive no começo - o harth entrega
`{type = "resize", w, h}`. O tabuleiro ocupa a tela toda menos o cabeçalho
(1 linha), as duas bordas da caixa e a linha de ajuda (1):

```lua
function app.update(m, model)
  if m.type == "resize" then
    model.gw = math.max(1, m.w - 2)
    model.gh = math.max(1, m.h - 4)
  elseif m.type == "key" and m.name == "q" then
    return model, harth.cmd.quit()
  end
  return model
end
```

`math.max(1, ...)` protege contra terminais minúsculos - largura negativa
quebraria o `buffer.new`.

`update` muta o model e o devolve - o harth não exige imutabilidade. Mas
nunca reaproveite o mesmo Buffer na `view`: o programa guarda o último frame
para diffar e um buffer reciclado congela a tela.

## Exercícios

- adicione `speed` ao model e use no timer mais tarde;
- faça `r` resetar o model pro estado inicial (dica: extraia uma função
  `new_model()` usada no `init` e no reset).
