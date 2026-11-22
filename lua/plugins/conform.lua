return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        tex = { "tex_trim_whitespace" },
      },
      formatters = {
        tex_trim_whitespace = {
          format = function(self, ctx, lines, callback)
            local excluded_envs = {
              -- Text and code
              verbatim = true,
              ["verbatim*"] = true,
              Verbatim = true,
              ["Verbatim*"] = true,
              BVerbatim = true,
              LVerbatim = true,
              alltt = true,
              lstlisting = true,
              minted = true,

              -- Tables
              table = true,
              ["table*"] = true,
              tabular = true,
              ["tabular*"] = true,
              tabularx = true,
              tabulary = true,
              longtable = true,
              supertabular = true,
              xltabular = true,
              array = true,

              -- Markdown, outside files and scripts
              filecontents = true,
              ["filecontents*"] = true,
              luacode = true,
              ["luacode*"] = true,
              pycode = true,
              pyblock = true,
              markdown = true,
            }

            local out_lines = {}
            local current_env = nil

            for _, line in ipairs(lines) do
              if not current_env then
                local env = line:match("\\begin%{([%w%*]+)%}")
                if env and excluded_envs[env] then
                  if not line:find("\\end{" .. env .. "}", 1, true) then
                    current_env = env
                  end
                  table.insert(out_lines, line)
                else
                  table.insert(out_lines, (line:gsub("%s+$", "")))
                end
              else
                table.insert(out_lines, line)
                if line:find("\\end{" .. current_env .. "}", 1, true) then
                  current_env = nil
                end
              end
            end

            callback(nil, out_lines)
          end,
        },
        prettier = {
          prepend_args = function(self, ctx)
            local wrap80 = vim.b[ctx.buf].wrap80_enabled or false

            return {
              "--prose-wrap",
              wrap80 and "always" or "preserve",
              "--print-width",
              "80",
            }
          end,
        },
      },
    },
  },
}
