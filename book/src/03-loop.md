# O loop Elm

Um app harth é um trio de funções:

- `init()` devolve o **model** (o estado do app, uma tabela qualquer) e,
  opcionalmente, um **comando**;
- `update(msg, model)` recebe uma **mensagem** e devolve o novo model (e
  talvez um comando);
- `view(model, size)` devolve um **Buffer** - a tela.

Mensagens são tabelas. As do harth têm `type`:

```lua
{ type = "key", name = "j" }   -- tecla
{ type = "resize", w = 80, h = 24 }
{ type = "quit" }
```

Comandos são efeitos: `harth.cmd.quit()` encerra o programa,
`harth.cmd.every(ms, fn)` agenda mensagens periódicas, e por aí vai.

## O modelo do Snake

```lua
function app.init()
  return {
    gw = 20, gh = 10,          -- tamanho do tabuleiro
    dir = { x = 1, y = 0 },    -- direção atual
    pending = nil,            -- direção pedida pelo jogador
    snake = { { x = 10, y = 5 }, { x = 9, y = 5 }, { x = 8, y = 5 } },
    food = { x = 15, y = 5 },
    score = 0,
  }
end
```

A cabeça é o primeiro elemento da lista; cada segmento é `{x, y}`.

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

`update` muta o model e o devolve - o harth não exige imutabilidade, mas
nunca reaproveite o mesmo Buffer na `view` (o programa guarda o último frame
para diffar; um buffer reciclado congela a tela).
