local formatter = require("devil.format")

local stl_augroup = vim.api.nvim_create_augroup("DevilStatusline", { clear = true })

vim.api.nvim_create_autocmd("User", {
  group = stl_augroup,
  pattern = "GitSignsUpdate",
  callback = function()
    vim.cmd("redrawstatus")
  end,
})

vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
  group = stl_augroup,
  callback = function()
    vim.cmd("redrawstatus")
  end,
})

vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = stl_augroup,
  callback = function(args)
    local bt = vim.bo[args.buf].buftype
    if bt ~= "" then
      return
    end

    if vim.b[args.buf].gitsigns_attached then
      return
    end

    local ok, gs = pcall(require, "gitsigns")
    if not ok then
      return
    end

    pcall(gs.attach, args.buf)
  end,
})

local ts_augroup = vim.api.nvim_create_augroup("DevilTreesitter", { clear = true })
local ts_missing_notified = {}
vim.api.nvim_create_autocmd("FileType", {
  group = ts_augroup,
  pattern = { "c", "lua", "rust", "zig", "go" },
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    local ok = pcall(vim.treesitter.start, args.buf)
    if not ok then
      if not ts_missing_notified[ft] then
        ts_missing_notified[ft] = true
        vim.notify(
          string.format("[treesitter] parser for `%s` is not installed; skipping TS features", ft),
          vim.log.levels.WARN
        )
      end
      return
    end

    local ok_ts, ts = pcall(require, "nvim-treesitter")
    if ok_ts then
      vim.bo[args.buf].indentexpr = ts.indentexpr
    end
  end,
})

local lsp_augroup = vim.api.nvim_create_augroup("DevilLspAutoformat", { clear = true })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = lsp_augroup,
  pattern = "*",
  callback = function(args)
    local bufnr = args.buf
    if not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end
    if vim.bo[bufnr].buftype ~= "" then
      return
    end
    if not vim.bo[bufnr].modifiable then
      return
    end
    if vim.api.nvim_buf_get_name(bufnr) == "" then
      return
    end

    formatter.format({ bufnr = args.buf, async = false })
  end,
})
