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

    local gs = vim.npcall(require, "gitsigns")
    if not gs then
      return
    end

    pcall(gs.attach, args.buf)
  end,
})

local hl_augroup = vim.api.nvim_create_augroup("DevilTextHighlight", { clear = true })
vim.api.nvim_create_autocmd({ "TextYankPost", "TextPutPost" }, {
  group = hl_augroup,
  callback = function()
    vim.hl.hl_op({ higroup = "Visual", timeout = 200 })
  end,
})

local dir_augroup = vim.api.nvim_create_augroup("DevilDirIcons", { clear = true })
local dir_icons_ns = vim.api.nvim_create_namespace("DevilDirIcons")

vim.api.nvim_create_autocmd("User", {
  group = dir_augroup,
  pattern = "DirReadPost",
  callback = function(args)
    local buf = args.buf
    local dir = vim.api.nvim_buf_get_name(buf)
    local icons = require("mini.icons")

    vim.api.nvim_buf_clear_namespace(buf, dir_icons_ns, 0, -1)
    for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
      local is_dir = line:sub(-1) == "/"
      local name = is_dir and line:sub(1, -2) or line
      local icon, hl
      if is_dir then
        icon, hl = icons.get("directory", name)
      else
        icon, hl = icons.get("file", vim.fs.joinpath(dir, name))
      end
      vim.api.nvim_buf_set_extmark(buf, dir_icons_ns, i - 1, 0, {
        virt_text = { { icon .. " ", hl } },
        virt_text_pos = "inline",
      })
    end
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

    local ts = vim.npcall(require, "nvim-treesitter")
    if ts then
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
