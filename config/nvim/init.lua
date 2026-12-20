-- AMBER-OS: neovim bez wtyczek. Zrodlo: ~/amber/config/nvim/init.lua (link w ~/.config/nvim)
-- LSP wbudowany w neovim (vim.lsp.config/enable): Python przez pylsp + ruff.
-- Domyslne skroty LSP: K opis, Ctrl-] definicja, grn zmiana nazwy, gra akcje, grr odwolania.

vim.g.mapleader = " "
local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.mouse = "a"
o.clipboard = "unnamedplus" -- schowek Wayland przez wl-clipboard
o.termguicolors = true
o.scrolloff = 5
o.updatetime = 300
o.completeopt = "menuone,noselect,popup"
o.path:append("**")         -- :find plik bez wtyczek

-- Paleta AMBER ----------------------------------------------------------------------------
vim.cmd("highlight clear")
vim.g.colors_name = "amber"
local c = {
    bg = "#090B0A", panel = "#171A15", line = "#211F17", amber = "#FFB000", light = "#FFD36A",
    dim = "#8A6A20", faint = "#4A3A12", ok = "#527B35", alarm = "#D64B32",
}
local function hl(group, spec) vim.api.nvim_set_hl(0, group, spec) end

hl("Normal", { fg = c.amber, bg = c.bg })
hl("NormalFloat", { fg = c.amber, bg = c.panel })
hl("FloatBorder", { fg = c.dim, bg = c.panel })
hl("CursorLine", { bg = c.line })
hl("CursorLineNr", { fg = c.light, bold = true })
hl("LineNr", { fg = c.faint })
hl("SignColumn", { bg = c.bg })
hl("WinSeparator", { fg = c.faint })
hl("StatusLine", { fg = c.bg, bg = c.amber, bold = true })
hl("StatusLineNC", { fg = c.dim, bg = c.panel })
hl("Visual", { bg = c.faint })
hl("Search", { fg = c.bg, bg = c.light })
hl("IncSearch", { fg = c.bg, bg = c.amber })
hl("CurSearch", { fg = c.bg, bg = c.amber })
hl("MatchParen", { fg = c.light, bold = true, underline = true })
hl("Pmenu", { fg = c.amber, bg = c.panel })
hl("PmenuSel", { fg = c.bg, bg = c.amber })
hl("Title", { fg = c.light, bold = true })
hl("Directory", { fg = c.light })
hl("NonText", { fg = c.faint })

hl("Comment", { fg = c.dim, italic = true })
hl("String", { fg = c.light })
hl("Constant", { fg = c.light })
hl("Number", { fg = c.light })
hl("Identifier", { fg = c.amber })
hl("Function", { fg = c.light, bold = true })
hl("Statement", { fg = c.amber, bold = true })
hl("Keyword", { fg = c.amber, bold = true })
hl("Type", { fg = c.amber, italic = true })
hl("PreProc", { fg = c.dim, bold = true })
hl("Special", { fg = c.light })
hl("Todo", { fg = c.bg, bg = c.light, bold = true })

hl("Error", { fg = c.alarm })
hl("ErrorMsg", { fg = c.alarm, bold = true })
hl("WarningMsg", { fg = c.light })
hl("DiagnosticError", { fg = c.alarm })
hl("DiagnosticWarn", { fg = c.light })
hl("DiagnosticInfo", { fg = c.amber })
hl("DiagnosticHint", { fg = c.dim })
hl("DiagnosticOk", { fg = c.ok })
hl("DiffAdd", { fg = c.ok })
hl("DiffChange", { fg = c.light })
hl("DiffDelete", { fg = c.alarm })
hl("Added", { fg = c.ok })
hl("Changed", { fg = c.light })
hl("Removed", { fg = c.alarm })

-- LSP ---------------------------------------------------------------------------------------
vim.lsp.config("pylsp", {
    cmd = { "pylsp" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "setup.py", "requirements.txt", ".git" },
})
vim.lsp.config("ruff", {
    cmd = { "ruff", "server" },
    filetypes = { "python" },
    root_markers = { "pyproject.toml", "ruff.toml", ".git" },
})
vim.lsp.enable({ "pylsp", "ruff" })

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
        end
    end,
})
vim.diagnostic.config({ virtual_text = true, severity_sort = true })

-- Skroty (spacja = leader) -------------------------------------------------------------------
local map = vim.keymap.set
map("n", "<leader>f", function() vim.lsp.buf.format() end, { desc = "Formatuj (ruff)" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "Pliki (netrw)" })
map("n", "<leader>p", ":find ", { desc = "Znajdz plik" })
map("n", "<leader>g", "<cmd>tab terminal lazygit<cr>", { desc = "lazygit" })
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Diagnostyka pod kursorem" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
