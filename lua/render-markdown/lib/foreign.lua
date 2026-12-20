local str = require('render-markdown.lib.str')

---@class render.md.foreign.Mark
---@field row integer
---@field col integer
---@field end_col integer
---@field conceal? string
---@field line? render.md.mark.Line

---Conceals and inline virtual text other plugins place, e.g. snacks.nvim
---drawing $x^2$ as an image: they change what a row shows and so its width.
---@class render.md.Foreign
local M = {}

---@param buf integer
---@param ns integer own namespace, skipped
---@param range render.md.Range
---@return render.md.foreign.Mark[]
function M.get(buf, ns, range)
    local result = {} ---@type render.md.foreign.Mark[]
    local extmarks = vim.api.nvim_buf_get_extmarks(
        buf,
        -1,
        { range[1], 0 },
        { range[2], -1 },
        { details = true }
    )
    for _, extmark in ipairs(extmarks) do
        local row, col = extmark[2], extmark[3]
        local details = extmark[4] or {}
        if details.ns_id ~= ns and not details.invalid then
            local single = (details.end_row or row) == row
            local conceal = single and details.conceal or nil
            local inline = details.virt_text_pos == 'inline'
            local line = inline and details.virt_text or nil
            if conceal or line then
                result[#result + 1] = {
                    row = row,
                    col = col,
                    end_col = details.end_col or col,
                    conceal = conceal,
                    line = line,
                }
            end
        end
    end
    return result
end

---@param marks render.md.foreign.Mark[]
---@return string
function M.signature(marks)
    local parts = {} ---@type string[]
    for _, mark in ipairs(marks) do
        local text = {} ---@type string[]
        for _, chunk in ipairs(mark.line or {}) do
            text[#text + 1] = chunk[1]
        end
        parts[#parts + 1] = ('%d:%d:%d:%s:%s'):format(
            mark.row,
            mark.col,
            mark.end_col,
            mark.conceal or '-',
            table.concat(text)
        )
    end
    return table.concat(parts, '\n')
end

---@param line? render.md.mark.Line
---@return integer
function M.width(line)
    return str.line_width(line)
end

return M
