-- Switch the LTeX+ checking language at runtime
local function set_ltex_lang(lang)
  local clients = vim.lsp.get_clients({ name = "ltex_plus" })
  if #clients == 0 then
    vim.notify("LTeX+ is not running", vim.log.levels.WARN)
    return
  end

  for _, client in ipairs(clients) do
    client.settings.ltex.language = lang
    -- Tell the server that the settings have changed
    client:notify("workspace/didChangeConfiguration", { settings = client.settings })
  end

  vim.notify("LTeX: " .. lang)
end

return {
  {
    "lervag/vimtex",
    -- VimTeX configuration goes here, e.g.
    -- latexmk-podman example with official texlive image
    --  echo '#!/bin/bash\n\npodman run --rm --network=none --security-opt=no-new-privileges -v "$(pwd)":/data -w /data "registry.gitlab.com/islandoftex/images/texlive:latest" latexmk "$@"' | tee "$HOME/.local/bin/latexmk" && chmod +x "$HOME/.local/bin/latexmk"
    --  echo '#!/bin/bash\n\npodman run --rm --network=none --security-opt=no-new-privileges -v "$(pwd)":/data -w /data "registry.gitlab.com/islandoftex/images/texlive:latest" latex "$@"' | tee "$HOME/.local/bin/latex" && chmod +x "$HOME/.local/bin/latex"
    --  echo '#!/bin/bash\n\npodman run --rm --network=none --security-opt=no-new-privileges -v "$(pwd)":/data -w /data "registry.gitlab.com/islandoftex/images/texlive:latest" bibtex "$@"' | tee "$HOME/.local/bin/bibtex" && chmod +x "$HOME/.local/bin/bibtex"
    --  echo '#!/bin/bash\n\npodman run --rm --network=none --security-opt=no-new-privileges -v "$(pwd)":/data -w /data "registry.gitlab.com/islandoftex/images/texlive:latest" biber "$@"' | tee "$HOME/.local/bin/biber" && chmod +x "$HOME/.local/bin/biber"
    -- tag = "v2.16",
    config = function()
      -- VimTeX configuration goes here, e.g.
      vim.g.vimtex_view_method = "zathura"
      -- If a package requires shell-escape, create a .latexmkrc file at the project root (next to main.tex) with:
      -- set_tex_cmds( '--shell-escape %O %S' );
    end,
  },
  {
    "barreiroleo/ltex_extra.nvim",
    ft = { "tex", "bib", "markdown", "plaintex" },
    dependencies = { "neovim/nvim-lspconfig" },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ltex_plus = {
          filetypes = { "tex", "bib", "markdown", "plaintex" },
          on_attach = function(client, bufnr)
            require("ltex_extra").setup({
              load_langs = { "pl-PL", "en-US" },
              init_check = true,
              path = vim.fn.stdpath("config") .. "/spell", -- where to store dictionaries
              log_level = "none",
            })
            -- Language switching keymaps (buffer-local)
            vim.keymap.set("n", "<localleader>cp", function()
              set_ltex_lang("pl-PL")
            end, { buffer = bufnr, desc = "LTeX: Polish" })

            vim.keymap.set("n", "<localleader>ce", function()
              set_ltex_lang("en-US")
            end, { buffer = bufnr, desc = "LTeX: English" })
          end,
          settings = {
            ltex = {
              language = "pl-PL", -- default language
              additionalRules = {
                enablePickyRules = true,
                motherTongue = "pl-PL",
              },
              checkFrequency = "save",
              dictionary = {
                ["pl-PL"] = { "vimtex", "LaTeX", "Neovim" },
                ["en-US"] = { "vimtex", "LaTeX", "Neovim" },
              },
              latex = {
                commands = {
                  ["\\qty[]{}{}"] = "dummy",
                  ["\\qty{}{}"] = "dummy",
                  ["\\unit[]{}"] = "dummy",
                  ["\\unit{}"] = "dummy",
                },
                environments = {
                  ["lstlisting"] = "ignore",
                },
              },
            },
          },
        },
      },
    },
  },
}
