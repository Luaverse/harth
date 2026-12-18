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
    name: string | nil
    w: number | nil
    h: number | nil
    seq: string | nil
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

  -- now_ms is an optional capability, not part of the base contract: the
  -- program uses it only when present. A driver that has it declares its own
  -- extending record, e.g.
  --   local record ClockedDriver is harth.Driver
  --     now_ms: function(self: ClockedDriver): number
  --   end
  interface Driver
    read: function(self: Driver, timeout_ms: number): string
    write: function(self: Driver, s: string)
    size: function(self: Driver): number, number
    rawmode: function(self: Driver, on: boolean)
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

  record WidthApi
    utf8_decode: function(s: string, i: number): number, number
    utf8_encode: function(cp: number): string
    char: function(cp: number): number
    string: function(s: string): number
  end

  record BufferApi
    new: function(w: number, h: number): Buffer
  end

  record LayoutApi
    text: function(str: string, style_id: number): Buffer
    hjoin: function(...: Buffer): Buffer
    vjoin: function(...: Buffer): Buffer
    box: function(opts: any): Buffer
    place: function(w: number, h: number, block: Buffer, halign: string, valign: string): Buffer
    wrap: function(block: Buffer, cols: number): Buffer
    truncate: function(block: Buffer, cols: number): Buffer
  end

  record StyleApi
    define: function(spec: any): Style
    sgr: function(id: Style, profile: string): string
    set_profile: function(profile: string)
    profile: function(): string
    none: Style
    reset: string
  end

  -- harth.ui is layout and style merged into one table.
  record UiApi
    text: function(str: string, style_id: number): Buffer
    hjoin: function(...: Buffer): Buffer
    vjoin: function(...: Buffer): Buffer
    box: function(opts: any): Buffer
    place: function(w: number, h: number, block: Buffer, halign: string, valign: string): Buffer
    wrap: function(block: Buffer, cols: number): Buffer
    truncate: function(block: Buffer, cols: number): Buffer
    define: function(spec: any): Style
    sgr: function(id: Style, profile: string): string
    set_profile: function(profile: string)
    profile: function(): string
    none: Style
    reset: string
  end

  record Binding
    keys: {string}
    help: string
    action: function() | nil
  end

  record Keymap
    bindings: {Binding}
    match: function(self: Keymap, m: Msg): Binding | nil
    short_help: function(self: Keymap): string
  end

  record KeymapApi
    new: function(bindings: {Binding}): Keymap
  end

  record Viewport
    width: number
    height: number
    update: function(self: Viewport, m: Msg, state: any): any, boolean
    view: function(self: Viewport, state: any): Buffer
  end

  record ViewportApi
    new: function(opts: any): Viewport
  end

  record Textinput
    width: number
    update: function(self: Textinput, m: Msg, state: any): any, boolean
    view: function(self: Textinput, state: any): Buffer
  end

  record TextinputApi
    new: function(opts: any): Textinput
  end

  record List
    width: number
    height: number
    update: function(self: List, m: Msg, state: any): any, boolean, any
    view: function(self: List, state: any): Buffer
  end

  record ListApi
    new: function(opts: any): List
  end

  record Help
    view: function(self: Help, w: number): Buffer
    full: function(self: Help, w: number): Buffer
  end

  record HelpApi
    new: function(bindings: {Binding}): Help
  end

  record ComponentsApi
    list: ListApi
    viewport: ViewportApi
    textinput: TextinputApi
    help: HelpApi
  end

  record Harness
    feed: function(self: Harness, bytes: string)
    key: function(self: Harness, name: string)
    resize: function(self: Harness, w: number, h: number)
    tick: function(self: Harness, ms: number)
    step: function(self: Harness, n: number | nil)
    screen: function(self: Harness): string
    expect: function(self: Harness, expected: string)
    write_log: function(self: Harness): string
  end

  record HarnessApi
    new: function(spec: any): Harness
  end

  record TestApi
    harness: HarnessApi
  end

  record SttyApi
    new: function(opts: any): Driver
  end

  record DriversApi
    stty: SttyApi
  end

  program: ProgramApi
  cmd: CmdApi
  msg: MsgApi
  key: KeyApi
  width: WidthApi
  buffer: BufferApi
  layout: LayoutApi
  style: StyleApi
  ui: UiApi
  keymap: KeymapApi
  components: ComponentsApi
  test: TestApi
  drivers: DriversApi
end

return harth
