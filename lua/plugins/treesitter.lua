return {
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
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
        hl(0, 'DjangoStructureEnd', { fg = '#5f7a45' })

        -- LOGIC TAGS: bold text, no box; closers are a dimmer version of the opener
        hl(0, 'DjangoIf', { fg = '#bb9af7', bold = true })
        hl(0, 'DjangoIfEnd', { fg = '#6e5a94' })
        hl(0, 'DjangoFor', { fg = '#7aa2f7', bold = true })
        hl(0, 'DjangoForEnd', { fg = '#4a6294' })

        -- BACKGROUND TAGS: faded or barely changed
        hl(0, 'DjangoQuiet', { fg = '#565f89' })
        hl(0, 'DjangoVar', { italic = true })
        hl(0, '@punctuation.special.htmldjango', { fg = '#565f89' }) -- {% %} {{ }} faded, no bg
      end

      hl_django_html()
      vim.api.nvim_create_autocmd('ColorScheme', { callback = hl_django_html })
    end,

    main = 'nvim-treesitter.configs', -- Sets main module to use for opts
    -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
    opts = {
      ensure_installed = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' },
      -- Autoinstall languages that are not installed
      auto_install = true,
      highlight = {
        enable = true,
        -- Some languages depend on vim's regex highlighting system (such as Ruby) for indent rules.
        --  If you are experiencing weird indenting issues, add the language to
        --  the list of additional_vim_regex_highlighting and disabled languages for indent.
        additional_vim_regex_highlighting = { 'ruby', 'htmldjango' },
      },
      indent = { enable = true, disable = { 'ruby' } },
    },
    -- There are additional nvim-treesitter modules that you can use to interact
    -- with nvim-treesitter. You should go explore a few and see what interests you:
    --
    --    - Incremental selection: Included, see `:help nvim-treesitter-incremental-selection-mod`
    --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
    --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
  },
}
-- vim: ts=2 sts=2 sw=2 et
