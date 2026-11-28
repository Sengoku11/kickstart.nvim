-- This file is automatically loaded by ba.autocommands.init.

-- Allows to move lines up and down.
vim.api.nvim_create_autocmd('UIEnter', {
  once = true,
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end

    -- ---- helpers (unchanged) ----
    local function prev_indent_str(lnum)
      local prev = vim.fn.prevnonblank(lnum - 1)
      if prev == 0 then
        return nil
      end
      return (vim.fn.getline(prev):match '^%s*' or '')
    end

    local function align_line_to_prev(lnum)
      local indent = prev_indent_str(lnum)
      if not indent then
        return 0
      end
      local line = vim.fn.getline(lnum)
      local old_indent = line:match '^%s*' or ''
      local content = line:sub(#old_indent + 1)
      vim.fn.setline(lnum, indent .. content)
      return #indent - #old_indent
    end

    local function align_range_to_prev(sline, eline)
      if sline > eline then
        sline, eline = eline, sline
      end
      for l = sline, eline do
        align_line_to_prev(l)
      end
    end

    local function is_visual_mode()
      return vim.fn.mode():match '[vV\22]' ~= nil
    end

    -- ---- fixed mover ----
    local function move_line(delta, visual)
      local last = vim.fn.line '$'

      if visual then
        -- Active visual selection (1-based) before leaving visual mode
        local s = vim.fn.line 'v'
        local e = vim.fn.line '.'
        if s > e then
          s, e = e, s
        end

        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'nx', false)

        -- Clamp shift so we don't run off the buffer
        local max_down = last - e
        local max_up = -(s - 1)
        local shift = delta
        if shift > max_down then
          shift = max_down
        end
        if shift < max_up then
          shift = max_up
        end
        if shift == 0 then
          vim.cmd(s == e and ('normal! ' .. s .. 'GV') or ('normal! ' .. s .. 'GV' .. e .. 'G'))
          return
        end

        -- Use absolute :move targets to dodge edge cases
        local cmd
        if shift > 0 then
          -- place range after line (e + shift)
          cmd = string.format(':%d,%dmove %d', s, e, e + shift)
        else
          -- place range above start: after (s + shift - 1)
          cmd = string.format(':%d,%dmove %d', s, e, s + shift - 1)
        end
        vim.cmd(cmd)

        -- Recompute new selection bounds and align
        local ns, ne = s + shift, e + shift
        align_range_to_prev(ns, ne)

        -- Reselect the moved block in linewise visual mode
        vim.cmd(ns == ne and ('normal! ' .. ns .. 'GV') or ('normal! ' .. ns .. 'GV' .. ne .. 'G'))
      else
        -- Single-line move (works in both Normal and Insert mode)
        local in_insert = vim.fn.mode() == 'i'
        local cur = vim.api.nvim_win_get_cursor(0) -- {row, col}
        local row, col = cur[1], cur[2]

        local max_down = last - row
        local max_up = -(row - 1)
        local shift = delta
        if shift > max_down then
          shift = max_down
        end
        if shift < max_up then
          shift = max_up
        end
        if shift == 0 then
          return
        end

        if shift > 0 then
          vim.cmd('move .+' .. shift)
        else
          -- For moving up by |shift|, the canonical form is .-(|shift|+1)
          vim.cmd('move .-' .. (-shift + 1))
        end

        local new_row = row + shift
        local indent_delta = align_line_to_prev(new_row)
        local new_line = vim.fn.getline(new_row)
        local max_col = in_insert and #new_line or math.max(0, #new_line - 1)
        local new_col = math.max(0, math.min(col + indent_delta, max_col))
        vim.api.nvim_win_set_cursor(0, { new_row, new_col })
      end
    end

    local function move_up()
      move_line(-1, is_visual_mode())
    end
    local function move_down()
      move_line(1, is_visual_mode())
    end

    -- ---- keymaps  ----
    local map, base = vim.keymap.set, { noremap = true, silent = true }
    map({ 'n', 'x' }, '<A-Up>', move_up, vim.tbl_extend('force', base, { desc = 'Move up & align' }))
    map({ 'n', 'x' }, '<A-Down>', move_down, vim.tbl_extend('force', base, { desc = 'Move down & align' }))
    map({ 'n', 'x' }, '<A-k>', move_up, vim.tbl_extend('force', base, { desc = 'Move up & align (Alt-k)' }))
    map({ 'n', 'x' }, '<A-j>', move_down, vim.tbl_extend('force', base, { desc = 'Move down & align (Alt-j)' }))

    map('i', '<A-Up>', move_up, vim.tbl_extend('force', base, { desc = 'Move up & align' }))
    map('i', '<A-Down>', move_down, vim.tbl_extend('force', base, { desc = 'Move down & align' }))
    map('i', '<A-k>', move_up, vim.tbl_extend('force', base, { desc = 'Move up & align (Alt-k)' }))
    map('i', '<A-j>', move_down, vim.tbl_extend('force', base, { desc = 'Move down & align (Alt-j)' }))
  end,
})
