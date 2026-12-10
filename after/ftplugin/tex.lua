-- Non-breaking space (~) after single-letter words in Polish .tex files

--Run only when vimtex is active in this buffer
if vim.fn.exists("b:vimtex") == 0 then
  return
end

local function detect_polish()
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)

  -- 1. % LTeX: language=pl-PL
  for _, l in ipairs(lines) do
    local lang = l:match("^%s*%%%s*LTeX:.-language%s*=%s*([%w%-]+)")
    if lang then
      return lang:lower():sub(1, 2) == "pl"
    end
  end

  -- 2. % vim: spelllang=pl  (take the first language from the list)
  for _, l in ipairs(lines) do
    local sl = l:match("vim:.-spelllang=([%w_,]+)")
    if sl then
      return sl:lower():match("^[^,]+"):sub(1, 2) == "pl"
    end
  end

  -- 3. No language info -> assume Polish
  return true
end

vim.b.pl_nbsp = detect_polish()

local letters = "aiouwzkAIOUWZK"

vim.api.nvim_create_autocmd("InsertCharPre", {
  buffer = 0,
  callback = function()
    if vim.v.char ~= " " or not vim.b.pl_nbsp then
      return
    end

    local col = vim.fn.col(".") - 1
    local before = vim.api.nvim_get_current_line():sub(1, col)

    -- Single letter at line start or after space / { / ( / ~
    if not (before:match("^[" .. letters .. "]$") or before:match("[%s{(~][" .. letters .. "]$")) then
      return
    end

    -- Skip math mode and comments
    local okm, inmath = pcall(vim.fn["vimtex#syntax#in_mathzone"])
    if okm and inmath == 1 then
      return
    end
    local okc, incom = pcall(vim.fn["vimtex#syntax#in_comment"])
    if okc and incom == 1 then
      return
    end

    vim.v.char = "~"
  end,
})

-- Re-detect language after saving (in case the magic comment changed)
vim.api.nvim_create_autocmd("BufWritePost", {
  buffer = 0,
  callback = function()
    vim.b.pl_nbsp = detect_polish()
  end,
})

-- Manual toggle in case detection gets it wrong
vim.api.nvim_buf_create_user_command(0, "PlNbspToggle", function()
  vim.b.pl_nbsp = not vim.b.pl_nbsp
  print("Non-breaking spaces: " .. (vim.b.pl_nbsp and "ON" or "OFF"))
end, {})

-- Toggle shortcut
vim.keymap.set("n", "<localleader>lp", function()
  vim.b.pl_nbsp = not vim.b.pl_nbsp
  vim.notify("Non-breaking spaces: " .. (vim.b.pl_nbsp and "ON" or "OFF"))
end, { buffer = 0, desc = "Toggle Polish non-breaking spaces" })
