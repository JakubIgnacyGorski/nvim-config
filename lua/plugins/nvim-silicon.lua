local has_silicon = vim.fn.executable("silicon") == 1

if not has_silicon then
  local cargo_silicon = vim.env.HOME .. "/.cargo/bin/silicon"

  if vim.fn.executable(cargo_silicon) == 1 then
    -- Dedicated directory that exposes only the silicon binary
    local shim_dir = vim.fn.stdpath("data") .. "/shims"
    local shim = shim_dir .. "/silicon"
    vim.fn.mkdir(shim_dir, "p")

    -- Create the symlink only if it does not exist yet
    if not (vim.uv or vim.loop).fs_lstat(shim) then
      (vim.uv or vim.loop).fs_symlink(cargo_silicon, shim)
    end

    -- Affects only this Neovim instance and its child processes
    vim.env.PATH = shim_dir .. ":" .. vim.env.PATH
    has_silicon = vim.fn.executable("silicon") == 1
  end
end

return {
  {
    -- Silicon need to be installed on the system: https://github.com/Aloxaf/silicon
    "michaelrommel/nvim-silicon",
    enabled = has_silicon,
    cmd = "Silicon",
    main = "nvim-silicon",
    keys = {
      {
        "<leader>cv",
        function()
          require("nvim-silicon").clip()
        end,
        mode = { "n", "v" },
        desc = "Code screenshot to clipboard",
      },
      {
        "<leader>cV",
        function()
          require("nvim-silicon").file()
        end,
        mode = { "n", "v" },
        desc = "Code screenshot to file",
      },
    },
    opts = {
      font = "JetBrainsMono Nerd Font=34", -- Must be installed on the system
      theme = "Dracula",

      background = "#00000000",
      pad_horiz = 0,
      pad_vert = 0,
      shadow = nil,

      output = function()
        -- Default: Neovim's current working directory
        local dir = "."

        if vim.fn.executable("xdg-user-dir") == 1 then
          local pictures = vim.trim(vim.fn.system({ "xdg-user-dir", "PICTURES" }))

          -- xdg-user-dir returns $HOME when the directory is not configured
          if pictures ~= "" and pictures ~= vim.env.HOME and vim.fn.isdirectory(pictures) == 1 then
            dir = pictures .. "/code-screenshots"
            -- Create the subdirectory if it does not exist
            vim.fn.mkdir(dir, "p")
          end
        end

        return dir .. "/code-" .. os.date("%Y%m%d-%H%M%S") .. ".png"
      end,
    },
  },
  {
    -- Fallback: only used when silicon is not installed
    "kristijanhusak/vim-carbon-now-sh",
    enabled = not has_silicon,
    keys = {
      { "<leader>cv", "<cmd>CarbonNowSh<CR>", mode = "n", desc = "CarbonNowSh" },
      { "<leader>cv", ":CarbonNowSh<CR>", mode = "v", desc = "CarbonNowSh selected code" },
    },
  },
}
