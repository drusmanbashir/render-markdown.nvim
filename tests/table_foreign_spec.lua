---@module 'luassert'

local util = require('tests.util')

describe('table with other plugins marks', function()
    it('sizes cells by what other plugins show', function()
        util.setup.text({
            '',
            '| A | B |',
            '| - | - |',
            '| $x^2$ | y |',
            '',
        }, { pipe_table = { cell = 'padded' } })
        -- another plugin replaces $x^2$ with a two cell image, as snacks does
        local ns = vim.api.nvim_create_namespace('foreign')
        vim.api.nvim_buf_set_extmark(0, ns, 3, 2, {
            end_col = 7,
            conceal = '',
            virt_text = { { 'XX', 'Normal' } },
            virt_text_pos = 'inline',
        })
        require('render-markdown.api').render({ buf = vim.api.nvim_get_current_buf() })
        vim.wait(0)
        util.assert_screen({
            '┌────┬───┐',
            '│ A  │ B │',
            '├────┼───┤',
            '│ XX │ y │',
            '└────┴───┘',
        })
    end)
end)
