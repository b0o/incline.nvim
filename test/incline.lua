Describe('the incline.init module', function()
  It('should be required as "incline"', function()
    Expect({ require, 'incline' }).To.Evaluate()
  end)

  It('should reposition the label after rotating equal-width splits', function()
    local api = vim.api
    local incline = require 'incline'
    local manager = require 'incline.manager'
    local columns = vim.o.columns
    vim.o.columns = 81
    vim.cmd.vsplit()
    vim.cmd.wincmd '='

    local ok, err = pcall(function()
      incline.setup {
        render = function()
          return 'window'
        end,
      }
      manager.update:immediate { refresh = true }
      local target = api.nvim_get_current_win()
      local label = assert(manager.win_get_winline(target))

      for _, event in ipairs { 'CursorHold', 'CursorHoldI' } do
        local before = api.nvim_win_get_position(target)[2]
        vim.cmd.wincmd 'R'
        Expect(api.nvim_win_get_position(target)[2]).Not.To.Equal(before)
        api.nvim_exec_autocmds(event, {})
        manager.update:immediate()
        Expect(api.nvim_win_get_config(label:win()).col).To.Equal(label:get_win_geom().col)
      end
    end)

    incline.disable()
    vim.cmd.only()
    vim.o.columns = columns
    assert(ok, err)
  end)
end)
