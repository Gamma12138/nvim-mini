local utils = require("devil.utils")

local M = {}

---Treesitter parsers managed by this config.
---@type string[]
local ts_parsers = {
  "c",
  "lua",
  "vim",
  "vimdoc",
  "query",
  "markdown",
  "markdown_inline",
  "rust",
  "zig",
  "go",
}

---Install/sync plugin sources through vim.pack.
local function plug_install()
  utils.plug_add({
    "nvim-treesitter/nvim-treesitter",
    "folke/tokyonight.nvim",
    "neovim/nvim-lspconfig",
    "lewis6991/gitsigns.nvim",
    "nvim-mini/mini.icons",
    "ibhagwan/fzf-lua",
    "stevearc/conform.nvim",
  })
end

---Configure installed plugins.
local function plug_setting()
  require("mini.icons").setup()

  require("devil.conform").setup()
  local ok_fzf, _ = pcall(require, "fzf-lua")
  if ok_fzf then
    require("fzf-lua").setup({})
  end

  require("gitsigns").setup({
    attach_to_untracked = true,
    watch_gitdir = { follow_files = true },
    on_attach = function()
      vim.cmd("redrawstatus")
    end,
  })

  require("nvim-treesitter").setup()
end

local function setup_builtin_tools()
  pcall(vim.cmd, "packadd nvim.undotree")
  pcall(vim.cmd, "packadd nvim.difftool")
end

---Install configured Treesitter parsers on demand.
local function install_treesitter_parsers()
  require("nvim-treesitter").install(ts_parsers)
end

---Register user commands for plugin/parser maintenance.
local function setup_user_commands()
  vim.api.nvim_create_user_command("PackSync", function()
    plug_install()
  end, { desc = "Install or sync configured vim.pack plugins" })

  vim.api.nvim_create_user_command("TSInstallAll", function()
    install_treesitter_parsers()
  end, { desc = "Install configured Treesitter parsers" })
end

---Bootstrap plugin layer and apply colorscheme fallback.
function M.setup()
  plug_install()
  setup_builtin_tools()
  plug_setting()
  setup_user_commands()

  -- Auto-install configured Treesitter parsers shortly after startup.
  vim.defer_fn(function()
    pcall(install_treesitter_parsers)
  end, 100)

  vim.cmd("colorscheme tokyonight")
end

return M
