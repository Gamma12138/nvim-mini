local severity_order = {
  vim.diagnostic.severity.ERROR,
  vim.diagnostic.severity.WARN,
  vim.diagnostic.severity.INFO,
  vim.diagnostic.severity.HINT,
}

local signs = {
  [vim.diagnostic.severity.ERROR] = "E",
  [vim.diagnostic.severity.WARN] = "W",
  [vim.diagnostic.severity.INFO] = "I",
  [vim.diagnostic.severity.HINT] = "H",
}

local status_hl = {
  [vim.diagnostic.severity.ERROR] = "StatusLineDiagError",
  [vim.diagnostic.severity.WARN] = "StatusLineDiagWarn",
  [vim.diagnostic.severity.INFO] = "StatusLineDiagInfo",
  [vim.diagnostic.severity.HINT] = "StatusLineDiagHint",
}

---Render severity counts as a statusline component.
---@param counts table<integer,integer>
---@return string
local function render_status(counts)
  local parts = {}
  for _, severity in ipairs(severity_order) do
    local count = counts[severity]
    if count and count > 0 then
      parts[#parts + 1] = ("%%#%s#%s%d%%*"):format(status_hl[severity], signs[severity], count)
    end
  end
  return table.concat(parts, " ")
end

---Default diagnostic configuration.
---@type vim.diagnostic.Opts
local opts = {
  virtual_text = { source = true },
  virtual_lines = false,
  underline = true,
  signs = {
    text = signs,

    numhl = {
      [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
      [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
      [vim.diagnostic.severity.INFO] = "DiagnosticSignInfo",
      [vim.diagnostic.severity.HINT] = "DiagnosticSignHint",
    },
  },
  update_in_insert = false,
  severity_sort = true,
  float = {
    source = "if_many",
    border = "rounded",
    style = "minimal",
    header = "",
  },
  jump = {
    wrap = true,
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({
        bufnr = bufnr,
        scope = "cursor",
        focus = false,
        border = "rounded",
      })
    end,
  },
  status = {
    format = render_status,
  },
}

local M = {}

---Tracks virtual_lines state for toggle command.
local virtual_lines_enabled = false

---Toggle diagnostic virtual_lines for the current session.
function M.toggle_virtual_lines()
  virtual_lines_enabled = not virtual_lines_enabled
  vim.diagnostic.config({
    virtual_text = virtual_lines_enabled and { source = true, current_line = false } or { source = true },
    virtual_lines = virtual_lines_enabled and { current_line = true } or false,
  })
  vim.notify(
    string.format("diagnostic virtual_lines: %s", virtual_lines_enabled and "on" or "off"),
    vim.log.levels.INFO
  )
end

---Apply diagnostic defaults and register related user commands.
function M.setup()
  vim.diagnostic.config(opts)
  vim.api.nvim_create_user_command("DiagVirtualLinesToggle", function()
    M.toggle_virtual_lines()
  end, { desc = "Toggle diagnostic virtual lines" })
end

return M
