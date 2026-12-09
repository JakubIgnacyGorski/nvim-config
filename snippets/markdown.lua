local ls = require("luasnip")
local s = ls.snippet
local i = ls.insert_node
local f = ls.function_node
local t = ls.text_node
local fmt = require("luasnip.extras.fmt").fmt
local events = require("luasnip.util.events")

local NBSP = "\194\160"

return {
  s(
    "mdref",
    fmt("[`{}`](#{})", {
      i(1, "reference"),
      f(function(args)
        return args[1][1]
      end, { 1 }),
    })
  ),
}, {
  s(
    {
      trig = "nbsp",
      wordTrig = false,
      priority = 1000,
    },
    t(NBSP),
    {
      callbacks = {
        [-1] = {
          [events.pre_expand] = function(_, event_args)
            local row = event_args.expand_pos[1]
            local col = event_args.expand_pos[2]
            local line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1] or ""
            if col > 0 and line:sub(col, col) == " " then
              vim.api.nvim_buf_set_text(0, row, col - 1, row, col, {})
            end
          end,
        },
      },
    }
  ),
}
