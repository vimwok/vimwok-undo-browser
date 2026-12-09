local M = {}
local backend = "native"

function M.setup(opts)
    backend = (opts and opts.backend) or "native"
    assert(backend == "native" or backend == "undotree", "Unknown undo browser backend")
end

function M.configure_undotree()
    -- Layout: left = diff, right = tree
    vim.g.undotree_WindowLayout = 2

    -- Show diff automatically when tree opens
    vim.g.undotree_DiffAutoOpen = 1
    vim.g.undotree_SetFocusWhenToggle = 1

    -- Compact visual tweaks
    vim.g.undotree_ShortIndicators = 1
    vim.g.undotree_SplitWidth = 40
    vim.g.undotree_DiffpanelHeight = 12
    vim.g.undotree_TreeNodeShape = "●" -- "●"
    vim.g.undotree_TreeVertShape = "│" -- "│"
    vim.g.undotree_TreeSplitShape = "" -- "╱"
    vim.g.undotree_TreeReturnShape = "" -- "╲"
end

function M.open()
    if backend == "undotree" then return vim.cmd.UndotreeToggle() end
    local buf, items, seen = vim.api.nvim_get_current_buf(), { { seq = 0, time = 0 } }, { [0] = true }
    local tree = vim.fn.undotree()
    local function collect(entries)
        for _, entry in ipairs(entries or {}) do
            if #items >= 2000 then return end
            if not seen[entry.seq] then items[#items + 1] = entry; seen[entry.seq] = true end
            collect(entry.alt)
        end
    end
    collect(tree.entries)
    table.sort(items, function(a, b) return a.seq > b.seq end)
    vim.ui.select(items, { prompt = "Undo history", format_item = function(entry)
        return string.format("%04d  %s%s", entry.seq,
            entry.seq == 0 and "Original text" or os.date("%Y-%m-%d %H:%M:%S", entry.time),
            entry.seq == tree.seq_cur and "  %" or "")
    end }, function(entry)
        if entry and vim.api.nvim_buf_is_loaded(buf) then
            local ok, err = pcall(vim.api.nvim_buf_call, buf, function() vim.cmd("undo " .. entry.seq) end)
            if not ok then vim.notify(tostring(err), vim.log.levels.ERROR) end
        end
    end)
end

return M
