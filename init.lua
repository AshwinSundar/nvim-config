-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.filetype.add {
  extension = {
    mjml = 'htmldjango',
  },
}

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- Highlights every 10th line number
vim.o.number = true
vim.api.nvim_set_hl(0, 'LineNrTenth', { fg = '#e0af68', bold = true })

function StatusCol()
  local hl = vim.v.lnum % 10 == 0 and '%#LineNrTenth#' or ''
  return '%s%=' .. hl .. '%l '
end

vim.o.statuscolumn = '%!v:lua.StatusCol()'

-- [[ Setting options ]]
require 'options'

-- [[ Basic Keymaps ]]
require 'keymaps'

-- [[ Install `lazy.nvim` plugin manager ]]
require 'lazy-bootstrap'

-- [[ Configure and install plugins ]]
require 'lazy-plugins'

-- Set colorscheme
vim.cmd.colorscheme 'catppuccin'

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
