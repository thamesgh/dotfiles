-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")


-- Markdown: <leader>cx toggles the task checkbox on the current line ([ ] <-> [x])
local function toggle_checkbox()
  local line = vim.api.nvim_get_current_line()
  local prefixes = { "^(%s*[-*+] )", "^(%s*%d+[.)] )" } -- bullet and numbered lists
  for _, prefix in ipairs(prefixes) do
    local new, n = line:gsub(prefix .. "%[ %]", "%1[x]", 1)
    if n == 0 then
      new, n = line:gsub(prefix .. "%[[xX]%]", "%1[ ]", 1)
    end
    if n > 0 then
      vim.api.nvim_set_current_line(new)
      return
    end
  end
end

local function map_checkbox(buf)
  vim.keymap.set("n", "<leader>cx", toggle_checkbox, { buffer = buf, desc = "Toggle checkbox" })
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("thames_markdown_checkbox", { clear = true }),
  pattern = "markdown",
  callback = function(ev)
    map_checkbox(ev.buf)
  end,
})

-- This file loads on VeryLazy, after FileType has fired for files opened at startup
for _, buf in ipairs(vim.api.nvim_list_bufs()) do
  if vim.bo[buf].filetype == "markdown" then
    map_checkbox(buf)
  end
end
