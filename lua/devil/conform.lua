local M = {}

function M.setup()
  local conform = vim.npcall(require, "conform")
  if not conform then
    return
  end

  conform.setup({
    formatters_by_ft = {
      go = { "gofumpt" },
      lua = { "stylua" },
      rust = { "rustfmt" },
      zig = { "zigfmt" },
    },
    notify_on_error = true,
  })
end

return M
