-- core/yamlfold.lua
--
-- 'foldexpr' for YAML. A fold starts at the line that opens a block, so the
-- key (or `- item`) is folded together with its children:
--
--   a:                 +-- 3 lines: a:
--     first: 1
--     second: 2
--
--   - a: value         +-- 2 lines: - a: value
--     b: value         - c: value
--   - c: value
--
-- Levels are derived from indentation, so no treesitter parser is needed.

local M = {}

local TAB = 8

-- `---` / `...` document markers do not open a block
local MARK = "^%-%-%-$"
local MARK_END = "^%.%.%.$"

-- `key: |`, `- >-`, `key: |2+` (comments are stripped beforehand)
local SCALAR_VALUE = ":%s*[|>][1-9]?[+-]?$"
local SCALAR_BARE = "^[|>][1-9]?[+-]?$"

local function split_indent(line)
  local ws = line:match("^[ \t]*")
  local width = 0
  for ch in ws:gmatch(".") do
    width = width + (ch == "\t" and TAB or 1)
  end
  return width, line:sub(#ws + 1)
end

local function is_sequence_item(rest)
  return rest == "-" or rest:match("^%-%s") ~= nil
end

---@param lines string[]
---@return string[] value of 'foldexpr' for every line
local function build(lines)
  local count = #lines

  local indent, content, seq, scalar, mark, comment = {}, {}, {}, {}, {}, {}
  for i = 1, count do
    local width, rest = split_indent(lines[i])
    local code = rest:gsub("%s+#.*$", ""):gsub("%s+$", "")
    local body = code:gsub("^%-%s+", "")

    indent[i] = width
    content[i] = rest ~= "" and rest:sub(1, 1) ~= "#"
    comment[i] = rest:sub(1, 1) == "#"
    seq[i] = content[i] and is_sequence_item(rest)
    -- `key: |`, `- |`, `- >-`: the value is a block scalar
    scalar[i] = content[i] and (code:find(SCALAR_VALUE) ~= nil or body:find(SCALAR_BARE) ~= nil)
    mark[i] = content[i] and (code:find(MARK) ~= nil or code:find(MARK_END) ~= nil)
  end

  -- nearest content line above / below, to see whether a line opens a block
  local prev_content, next_content = {}, {}
  local seen = nil
  for i = 1, count do
    prev_content[i] = seen
    if content[i] then
      seen = i
    end
  end
  seen = nil
  for i = count, 1, -1 do
    next_content[i] = seen
    if content[i] then
      seen = i
    end
  end

  local level = {} -- fold depth the line belongs to
  local opens = {} -- true when the line itself starts a fold
  local stack = {} -- open blocks: { child = indent of content, same = boolean }
  local literal = nil -- inside a block scalar: { indent = ..., level = ... }

  for i = 1, count do
    if not content[i] then
      -- resolved below
    elseif literal and indent[i] > literal.indent then
      -- text of a block scalar: no folds of its own
      level[i] = literal.level
    else
      literal = nil

      local width = indent[i]
      local child, same = nil, false

      if not mark[i] then
        local j = next_content[i]
        if j then
          if indent[j] > width then
            child = indent[j]
          elseif indent[j] == width and seq[j] and not seq[i] then
            -- `key:` followed by the sequence at the same indentation
            child, same = width, true
          end
        end
      end

      while #stack > 0 do
        local top = stack[#stack]
        if top.child > width or (top.same and not seq[i]) then
          table.remove(stack)
        else
          break
        end
      end

      if child then
        level[i] = #stack + 1
        opens[i] = true
        table.insert(stack, { child = child, same = same })
        if scalar[i] then
          literal = { indent = width, level = level[i] }
        end
      else
        level[i] = #stack
      end
    end
  end

  -- Blank and comment-only lines join the block that contains both
  -- neighbours, so they neither split a fold nor glue two of them together.
  for i = 1, count do
    if not content[i] then
      local prev, next_line = prev_content[i], next_content[i]
      local value = 0

      if next_line then
        local enclosing = level[next_line] - (opens[next_line] and 1 or 0)
        value = prev and math.min(level[prev], enclosing) or enclosing
      elseif prev and comment[i] then
        -- a trailing comment still belongs to the block above it
        value = level[prev]
      end

      level[i] = math.max(value, 0)
    end
  end

  local result = {}
  for i = 1, count do
    result[i] = opens[i] and (">" .. level[i]) or level[i]
  end
  return result
end

-- buf -> { tick = number, levels = string[] }, dropped when the buffer changes
local cache = setmetatable({}, { __mode = "k" })

local function get_levels(buf)
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local entry = cache[buf]

  if entry and entry.tick == tick then
    return entry.levels
  end

  entry = {
    tick = tick,
    levels = build(vim.api.nvim_buf_get_lines(buf, 0, -1, false)),
  }
  cache[buf] = entry

  return entry.levels
end

--- Lua callbacks for 'foldexpr' get no argument: the line is in v:lnum.
function M.foldexpr(lnum)
  lnum = type(lnum) == "number" and lnum or vim.v.lnum
  return get_levels(vim.api.nvim_get_current_buf())[lnum] or 0
end

return M
