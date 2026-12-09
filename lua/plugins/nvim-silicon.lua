return {
  {
    -- Silicon need to be installed on the system: https://github.com/Aloxaf/silicon
    "michaelrommel/nvim-silicon",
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
        return "./code-" .. os.date("%Y%m%d-%H%M%S") .. ".png"
      end,
    },
  },
}
