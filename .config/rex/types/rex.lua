---@meta

---@class rex.Ctx
---@field session_id? string
---@field block_id? string
---@field client_id? string
---@field origin? string
---@field server? string

---@class rex.KeyEvent
---@field keybinding string
---@field prefix? string[]

---@class rex.Binding
---@field key string
---@field mode? string
---@field action? string
---@field fn? fun(ctx: rex.Ctx, ev: rex.KeyEvent): boolean?
---@field args? table
---@field source string

---@class rex.Mode
---@field name string
---@field exclusive boolean
---@field source string

---@class rex.ActionSpec
---@field name string
---@field title string
---@field run fun(ctx: rex.Ctx, args: table): any
---@field description? string
---@field category? string
---@field keywords? string
---@field args? table<string, string>|table
---@field repeats? boolean

---@class rex.HostSpec
---@field label string
---@field endpoints? string[]
---@field endpoint? string
---@field id? string
---@field icon? string

---@class rex.ExecOpts
---@field cwd? string
---@field env? table<string, string|false>
---@field clear_env? boolean
---@field stdin? string|boolean
---@field timeout? number
---@field stdout? false|fun(chunk: string)
---@field stderr? false|fun(chunk: string)
---@field text? boolean
---@field detach? boolean

---@class rex.ExecResult
---@field code integer
---@field signal? string
---@field stdout string
---@field stderr string
---@field timed_out boolean
---@field ok boolean

---@class rex.ExecHandle
---@field pid integer
local ExecHandle = {}
---@param seconds? number
---@return rex.ExecResult?, string?
function ExecHandle:wait(seconds) end
---@param data string
---@return true?, string?
function ExecHandle:write(data) end
function ExecHandle:close_stdin() end
---@param signal? string|integer
function ExecHandle:kill(signal) end
---@return boolean
function ExecHandle:running() end

---@class rex.Timer
local Timer = {}
function Timer:cancel() end
---@return boolean
function Timer:active() end

---@class rex.Layout

---@class rex.TerminalOptions
---@field command? string[]
---@field shell? string
---@field cwd? string
---@field initial_input? string
---@field exit? { on_completion: boolean }

---@class rex.MatchOpts
---@field prefix? string

---@class rex.Matcher
---@overload fun(opts?: rex.MatchOpts): rex.Matcher

---@alias rex.Result table?

---@class rex.SessionApi
---@field view fun(args?: table): rex.Result, string?
---@field list_blocks fun(args?: table): rex.Result, string?
---@field list_clients fun(args?: table): rex.Result, string?
---@field describe_block fun(args: table): rex.Result, string?
---@field new_window fun(args: table): rex.Result, string?
---@field new_split fun(args: table): rex.Result, string?
---@field new_block fun(args: table): rex.Result, string?
---@field new_layer fun(args: table): rex.Result, string?
---@field close_window fun(args: table): rex.Result, string?
---@field close_layer fun(args: table): rex.Result, string?
---@field move_block fun(args: table): rex.Result, string?
---@field swap_blocks fun(args: table): rex.Result, string?
---@field detach_block fun(args: table): rex.Result, string?
---@field float_block fun(args: table): rex.Result, string?
---@field zoom_block fun(args: table): rex.Result, string?
---@field resize_pane fun(args: table): rex.Result, string?
---@field resize_layer fun(args: table): rex.Result, string?
---@field raise_layer fun(args: table): rex.Result, string?
---@field lower_layer fun(args: table): rex.Result, string?
---@field move_window fun(args: table): rex.Result, string?
---@field focus_block fun(args: table): rex.Result, string?
---@field focus_window fun(args: table): rex.Result, string?
---@field focus_direction fun(args: table): rex.Result, string?
---@field focus_next_pane fun(args?: table): rex.Result, string?
---@field focus_previous_pane fun(args?: table): rex.Result, string?
---@field focus_next_window fun(args?: table): rex.Result, string?
---@field focus_previous_window fun(args?: table): rex.Result, string?
---@field set_label fun(args: table): rex.Result, string?
---@field set_window_label fun(args: table): rex.Result, string?
---@field set_block_label fun(args: table): rex.Result, string?
---@field attach fun(args?: table): rex.Result, string?
---@field detach fun(args?: table): rex.Result, string?
---@field help fun(args?: table): rex.Result, string?
---@field [string] fun(args?: table): rex.Result, string?

---@class rex.BlockApi
---@field call fun(creator: string, method: string, args?: table): rex.Result, string?

---@class rex.ServerApi
---@field session rex.SessionApi
---@field block rex.BlockApi
---@field call fun(method: string, args?: table): rex.Result, string?

---@class rex.Exec
---@overload fun(argv: string[], opts?: rex.ExecOpts): rex.ExecResult?, string?
---@field start fun(argv: string[], opts?: rex.ExecOpts): rex.ExecHandle?, string?

---@class rex
---@field session rex.SessionApi
---@field block rex.BlockApi
---@field exec rex.Exec
---@field args? table Script only.
---@field session_id? string Script only.
---@field block_id? string Script only.
rex = {}

---@overload fun(key: string, fn: fun(ctx: rex.Ctx, ev: rex.KeyEvent): boolean?)
---@param key string
---@param action string
---@param args? table
function rex.bind(key, action, args) end

---@overload fun(spec: { mode: string })
---@overload fun(binding: rex.Binding): integer
---@param key string
---@param target? string|function
---@return integer
function rex.unbind(key, target) end

---@param name string
---@param options? { exclusive?: boolean }
function rex.mode(name, options) end

---@param filter? { key?: string, mode?: string, action?: string }
---@return rex.Binding[]
function rex.bindings(filter) end

---@return rex.Mode[]
function rex.modes() end

---@param spec rex.ActionSpec
function rex.action(spec) end

---@param name string
---@param args? table
---@return any, string?
function rex.invoke(name, args) end

rex.client = {}

---@param name string
---@param args? table
function rex.client.queue(name, args) end

---@param method string
---@param args? table
---@return rex.Result, string?
function rex.call(method, args) end

rex.layout = {}

---@param spec { flavor: string, options?: rex.TerminalOptions|table }
---@return rex.Layout
function rex.layout.block(spec) end

---@param ratio number
---@param a rex.Layout
---@param b rex.Layout
---@return rex.Layout
function rex.layout.horizontal(ratio, a, b) end

---@param ratio number
---@param a rex.Layout
---@param b rex.Layout
---@return rex.Layout
function rex.layout.vertical(ratio, a, b) end

---@param event string
---@param fn fun(ctx: rex.Ctx, ev: table)
function rex.on(event, fn) end

---@param event string
---@param filter? table|fun(ev: table, ctx: rex.Ctx): boolean
---@param timeout? number
---@return table?, rex.Ctx|string
function rex.wait(event, filter, timeout) end

---@param seconds number
function rex.sleep(seconds) end

---@param code? integer
function rex.stop(code) end

---@param spec rex.HostSpec
function rex.host(spec) end

---@return string[]
function rex.servers() end

---@param label string
---@return rex.ServerApi
function rex.server(label) end

---@param key string
---@param value boolean|number|string|table
function rex.set(key, value) end

---@class rex.MatchApi
---@field uuid rex.Matcher
---@field id rex.Matcher
---@field name rex.Matcher
---@field any rex.Matcher
---@field under fun(dir: string): rex.Matcher
rex.match = {}

---@param seconds number
---@param fn fun(ctx: rex.Ctx)
---@return rex.Timer
function rex.after(seconds, fn) end

---@param seconds number
---@param fn fun(ctx: rex.Ctx)
---@return rex.Timer
function rex.every(seconds, fn) end

---@alias rex.UiReason 'cancelled'|'timeout'|'no_client'|'unsupported'|'busy'|'failed'
---@alias rex.Icon 'document'|'folder'|'branch'|'terminal'|'code'|'server'|'database'|'package'|'globe'|'link'|'person'|'tag'|'clock'|'star'|'gear'|'plus'

---@class rex.InputSpec
---@field title string
---@field placeholder? string
---@field value? string
---@field confirm? string
---@field timeout? number

---@class rex.PickItem
---@field id string
---@field title? string
---@field subtitle? string
---@field icon? rex.Icon
---@field detail? string
---@field selected? boolean

---@class rex.PickSpec: rex.InputSpec
---@field items (rex.PickItem|string)[]
---@field multiple? boolean
---@field allow_other? boolean

rex.ui = {}

---@param spec rex.InputSpec
---@return string?, rex.UiReason?, string?
function rex.ui.input(spec) end

---@param spec rex.PickSpec
---@return string|string[]|{ text: string }|nil, rex.UiReason?, string?
function rex.ui.pick(spec) end

rex.json = {}

---@param value any
---@param opts? { indent?: boolean }
---@return string?, string?
function rex.json.encode(value, opts) end

---@param text string
---@return any, string?
function rex.json.decode(text) end

---@overload fun(message: string)
---@param level 'debug'|'info'|'warn'|'error'
---@param message string
function rex.log(level, message) end
