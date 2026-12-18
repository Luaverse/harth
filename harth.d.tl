-- Type declarations for the harth aggregate module (v0.1).
-- Teal users: require("harth") with this file on TL_PATH/package.path.
-- Only the aggregate module is declared; require("harth.<submodule>") is untyped.

local record harth
  record Size
    w: number
    h: number
  end

  record Msg
    type: string
    name: string
    w: number
    h: number
  end

  record Context
    after: function(number, Msg)
    every: function(number, Msg)
    quit: function()
  end

  -- Runtime result is Msg | {Msg} | nil; Teal cannot discriminate that
  -- union (record vs array of records), so it is declared as any.
  type Cmd = function(Context): any

  record Buffer
    w: number
    h: number
    set: function(self: Buffer, x: number, y: number, text: string, style_id: integer)
    fill: function(self: Buffer, x: number, y: number, width: number, height: number, ch: string, style_id: integer)
    row: function(self: Buffer, y: number): string
    resize: function(self: Buffer, width: number, height: number)
    clone: function(self: Buffer): Buffer
    equal: function(self: Buffer, other: Buffer): boolean
    text: function(self: Buffer): string
  end

  type Style = integer

  record Driver
    read: function(self: Driver, timeout_ms: number): string
    write: function(self: Driver, s: string)
    size: function(self: Driver): number, number
    rawmode: function(self: Driver, on: boolean)
    now_ms: function(self: Driver): number | nil
  end

  record Spec<Model>
    init: function(): Model, Cmd
    update: function(Msg, Model): Model, Cmd
    view: function(Model, Size): Buffer
    driver: Driver
  end

  record Program<Model>
    step: function(self: Program<Model>): boolean
    run: function(self: Program<Model>)
    send: function(self: Program<Model>, m: Msg)
    quit: function(self: Program<Model>)
  end

  record ProgramApi
    new: function<Model>(spec: Spec<Model>): Program<Model>
  end

  record CmdApi
    quit: function(): Cmd
    batch: function(...: Cmd): Cmd
    tick: function(ms: number, factory: function(): Msg): Cmd
    every: function(ms: number, factory: function(): Msg): Cmd
    run: function(fn: function(): Msg): Cmd
  end

  record MsgApi
    key: function(name: string): Msg
    resize: function(w: number, h: number): Msg
    quit: function(): Msg
  end

  record KeyApi
    matches: function(m: Msg, spec: string): boolean
    text: function(m: Msg): string | nil
  end

  program: ProgramApi
  cmd: CmdApi
  msg: MsgApi
  key: KeyApi
end

return harth
