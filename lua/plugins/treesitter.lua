return {
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false, -- main branch does not support lazy-loading
    build = ':TSUpdate',
    init = function()
      -----
      -- custom python syntax highlighting --
      -- define python syntax patterns here --
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'python',
        callback = function()
          vim.fn.clearmatches() -- remove old matches so they don't pile up

          -- STRUCTURAL TOKENS
          vim.fn.matchadd('PyDef', [[^\s*\zs\(async \)\?def \w\+]]) -- function defs
          vim.fn.matchadd('PyClass', [[^\s*\zsclass \w\+]]) -- function defs
          vim.fn.matchadd('PyReturn', [[^\s*\zsreturn\>]]) -- return statement
          vim.fn.matchadd('PyYield', [[^\s*\zsyield\>]]) -- yield statement
          vim.fn.matchadd('PyRaise', [[^\s*\zsraise\>]]) -- raise exception
        end,
      })

      local function hl_python()
        local hl = vim.api.nvim_set_hl

        -- STRUCTURAL TOKENS
        hl(0, 'PyDef', { bg = '#00ff00', fg = 'black', bold = true })
        hl(0, 'PyClass', { bg = '#00aa00', fg = 'black', bold = true })
        hl(0, 'PyReturn', { bg = '#0000ff', bold = true })
        hl(0, 'PyYield', { bg = '#fdda0d', fg = 'black', bold = true })
        hl(0, 'PyRaise', { bg = '#ff0000', bold = true })
      end

      hl_python()
      -- Keeps custom highlighting after a theme change
      vim.api.nvim_create_autocmd('ColorScheme', { callback = hl_python })

      -----
      -- custom htmldjango syntax highlighting --
      -- define django template syntax patterns here --
      vim.api.nvim_create_autocmd('FileType', {
        pattern = 'htmldjango',
        callback = function()
          vim.fn.clearmatches() -- remove old matches so they don't pile up

          -- STRUCTURAL TAGS
          vim.fn.matchadd('DjangoStructure', [[{% \zs\(include\|extends\) "[^"]*"]])
          vim.fn.matchadd('DjangoStructure', [[{% \zsblock \w\+]])
          vim.fn.matchadd('DjangoStructure', [[{% \zswith \w\+]])
          vim.fn.matchadd('DjangoStructureEnd', [[{% \zsendblock\( \w\+\)\?]])
          vim.fn.matchadd('DjangoStructureEnd', [[{% \zsendwith\ ]])

          -- LOGIC TAGS (keywords only, don't include conditions)
          vim.fn.matchadd('DjangoIf', [[{% \zs\(if\|elif\|else\)\>]])
          vim.fn.matchadd('DjangoIfEnd', [[{% \zsendif\>]])
          vim.fn.matchadd('DjangoFor', [[{% \zs\(for\|empty\)\>]])
          vim.fn.matchadd('DjangoForEnd', [[{% \zsendfor\>]])

          -- BACKGROUND TAGS (fade out the tag syntax so the content is more prominent)
          vim.fn.matchadd('DjangoQuiet', [[{% \zsload\( \w\+\)*]])
          vim.fn.matchadd('DjangoVar', [[{{ \zs.\{-}\ze }}]])
        end,
      })

      local function hl_django_html()
        local hl = vim.api.nvim_set_hl

        -- STRUCTURAL TAGS: the only background in the file
        hl(0, 'DjangoStructure', { bg = '#2a3a2a', fg = '#9ece6a', bold = true })
        hl(0, 'DjangoStructureEnd', { bg = '#2a3a2a', fg = '#9ece6a' })

        -- LOGIC TAGS: bold text, no box; closers are a dimmer version of the opener
        hl(0, 'DjangoIf', { fg = '#bb9af7', bold = true })
        hl(0, 'DjangoIfEnd', { fg = '#6e5a94' })
        hl(0, 'DjangoFor', { fg = '#7aa2f7', bold = true })
        hl(0, 'DjangoForEnd', { fg = '#4a6294' })

        -- BACKGROUND TAGS: faded or barely changed
        hl(0, 'DjangoQuiet', { fg = '#aaaaaa' })
        hl(0, 'DjangoVar', { bg = '#eedd00', italic = true })
        hl(0, '@punctuation.special.htmldjango', { fg = '#565f89' }) -- {% %} {{ }} faded, no bg
      end

      hl_django_html()
      vim.api.nvim_create_autocmd('ColorScheme', { callback = hl_django_html })
    end,

    config = function()
      -- Replaces ensure_installed (no auto_install anymore, so list everything you use)
      require('nvim-treesitter').install {
        'bash',
        'c',
        'diff',
        'html',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'vim',
        'vimdoc',
        'python',
        'htmldjango',
      }

      -- Filetypes that should ALSO keep Vim regex highlighting
      local regex_also = { ruby = true, htmldjango = true }
      -- Filetypes where treesitter indent should NOT be used
      local no_ts_indent = { ruby = true }

      -- Replaces highlight = { enable = true } and indent = { enable = true }
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('my-treesitter', { clear = true }),
        callback = function(args)
          local buf = args.buf
          -- pcall: silently skip filetypes with no installed parser
          if not pcall(vim.treesitter.start, buf) then
            return
          end

          local ft = vim.bo[buf].filetype
          if regex_also[ft] then
            vim.bo[buf].syntax = 'ON'
          end
          if not no_ts_indent[ft] then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
-- vim: ts=2 sts=2 sw=2 et
