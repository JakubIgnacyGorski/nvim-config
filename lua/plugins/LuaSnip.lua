return {
  {
    "rafamadriz/friendly-snippets",
    config = function()
      local luasnip = require("luasnip")

      local function remove_itemize_snippet()
        local removed = false

        for _, filetype in ipairs({ "tex", "plaintex" }) do
          for _, snippet in ipairs(luasnip.get_snippets(filetype)) do
            if snippet.name == "Itemize" and snippet.trigger == "item" then
              snippet:invalidate()
              removed = true
            end
          end
        end

        if removed then
          luasnip.clean_invalidated()
        end
      end

      local group = vim.api.nvim_create_augroup("LuaSnipRemoveItemize", { clear = true })
      vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "LuasnipSnippetsAdded",
        callback = remove_itemize_snippet,
      })

      require("luasnip.loaders.from_vscode").lazy_load()
      require("luasnip.loaders.from_vscode").lazy_load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
      require("luasnip.loaders.from_lua").load({ paths = { vim.fn.stdpath("config") .. "/snippets" } })
      remove_itemize_snippet()
    end,
  },
}
