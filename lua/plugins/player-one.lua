return {
  'jackplus-xyz/player-one.nvim',
  opts = {
    theme = 'synth',
    master_volume = 0.05,
    theme_config = {
      synth = {
        CursorMoved = false,
        TextChangedI = false,
        CmdlineChanged = false,
        VimEnter = false,
      },
    },
  },
  -- plays sound when mode is changed --
  config = function(_, opts)
    require('player-one').setup(opts)

    vim.api.nvim_create_autocmd('ModeChanged', {
      callback = function()
        local new_mode = vim.v.event.new_mode
        if new_mode == 'i' then
          require('player-one.api').play {
            wave_type = 0,
            base_freq = 440,
            env_decay = 0.05,
          }
        elseif new_mode == 'n' then
          require('player-one.api').play {
            wave_type = 0,
            base_freq = 392,
            env_decay = 0.25,
          }
        end
      end,
    })
  end,
}
