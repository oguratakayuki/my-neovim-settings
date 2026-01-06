-- init.lua の修正版
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Lazy.nvim ブートストラップ
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- プラグイン読み込み
require("lazy").setup("plugins")

-- ===== 基本設定 =====
vim.opt.clipboard = "unnamedplus,unnamed"
vim.opt.formatoptions = "jcroqlt"
vim.opt.textwidth = 80
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.joinspaces = false
vim.opt.smartindent = true
vim.opt.showmode = false
vim.opt.showtabline = 2
vim.opt.showcmd = false
vim.opt.number = true
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 15
vim.opt.scrolljump = 3
vim.opt.numberwidth = 1
vim.opt.cursorline = true
vim.opt.signcolumn = "yes" -- 変更: "number" → "yes"
vim.opt.expandtab = true
vim.opt.shiftround = true
vim.opt.autoindent = true
vim.opt.wildmenu = true
vim.opt.cmdheight = 1
vim.opt.laststatus = 3 -- 変更: 2 → 3 (新しいスタイル)
vim.opt.swapfile = false
vim.opt.tw = 0
vim.opt.termguicolors = true
vim.opt.pumblend = 10

-- ===== 古い設定の削除またはコメントアウト =====
-- ALE設定は削除 (nvim-lint, conform.nvim で代替)
-- vim.g.ale_disable_lsp = 1
-- vim.g.ale_lint_on_text_changed = 1
-- vim.g.ale_fixers = { ruby = 'rubocop' }
-- vim.g.ale_linters = {
--   jsx = {'eslint', 'flow'},
--   ruby = {'ruby', 'rubocop'},
--   javascript = {'eslint', 'flow'},
--   python = {'flake8'},
--   hcl = {}
-- }
-- vim.g.ale_sign_error = '🚫'
-- vim.g.ale_sign_warning = '✋'

-- ===== オートコマンド =====
vim.api.nvim_create_autocmd({ "InsertLeave", "CmdlineLeave" }, {
	pattern = "*",
	command = "call system('fcitx-remote -c')",
})

vim.api.nvim_create_autocmd("BufReadPost", {
	pattern = "*",
	callback = function()
		if vim.fn.line("'\"") > 0 and vim.fn.line("'\"") <= vim.fn.line("$") then
			vim.cmd('normal! g`"')
		end
	end,
})

-- 保存時にスペースやタブのみの行を削除
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function()
		vim.cmd([[%g/^[\t ]\+$/d]])
	end,
})

-- ===== キーマップの競合解消 =====
-- 新しいキーマップ設定 (plugins.luaに移行したものと競合しないように)
local function set_keymaps()
	-- ここでは基本的なキーマップのみ設定
	-- LSP関連のキーマップは plugins.lua の lspconfig 設定内で行う
	-- Telescope（既存のものは維持）
	vim.keymap.set("n", "<C-p>", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
	vim.keymap.set("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "Find files" })
	vim.keymap.set("n", "<leader>fg", "<cmd>Telescope live_grep<cr>", { desc = "Live grep" })
	vim.keymap.set("n", "<leader>fb", "<cmd>Telescope buffers<cr>", { desc = "Find buffers" })
	vim.keymap.set("n", "<leader>fh", "<cmd>Telescope help_tags<cr>", { desc = "Help tags" })
	-- ファイル操作
	vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })
	vim.keymap.set("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
	vim.keymap.set("n", "<leader>Q", "<cmd>qa!<cr>", { desc = "Force quit all" })
	-- ウィンドウ操作
	vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
	vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to down window" })
	vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to up window" })
	vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
	-- 削除する競合キーマップ（新しい設定と重複）
	-- vim.keymap.set('n', 'sf', '<cmd>Telescope find_files<cr>', { noremap = true })  -- 削除
	-- vim.keymap.set('n', 'sb', '<cmd>Telescope buffers<cr>', { noremap = true })     -- 削除
	-- vim.keymap.set('n', 'sh', '<cmd>Telescope help_tags<cr>', { noremap = true })   -- 削除
	-- ALE関連のキーマップ削除（新しいリンター/フォーマッター使用）
	-- vim.keymap.set('n', '<C-k>', '<Plug>(ale_previous_wrap)')  -- 削除
	-- vim.keymap.set('n', '<C-j>', '<Plug>(ale_next_wrap)')      -- 削除
	-- vim.keymap.set('n', 'fo', '<Plug>(ale_fix)')               -- 削除
	-- Coc.nvim関連削除（新しいLSP使用）
	-- vim.keymap.set('n', 'gd', '<Plug>(coc-definition)')       -- 削除
end

set_keymaps()

-- ===== 見た目の設定 =====
-- タブや不可視文字を常に表示
vim.opt.list = true
vim.opt.listchars = { tab = ">-", trail = "~", extends = ">", precedes = "<", nbsp = "%" }

-- カラースキーム（plugins.luaで設定するので削除）
-- vim.cmd.colorscheme("hybrid")  -- 削除

-- ===== 診断設定の更新 =====
vim.diagnostic.config({
	virtual_text = {
		source = "if_many", -- メッセージが長い場合のみ表示
		prefix = "●",
	},
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
})

-- 1. 自動表示の設定（中に入っている時は邪魔しないようにする）
vim.o.updatetime = 250
vim.api.nvim_create_autocmd("CursorHold", {
	callback = function()
		-- すでに「フローティングウィンドウ（中に入っている状態）」なら何もしない
		-- これがないと、中に入った瞬間に自動表示が上書きして追い出されます
		for _, win in ipairs(vim.api.nvim_list_wins()) do
			if vim.api.nvim_win_get_config(win).relative ~= "" then
				return
			end
		end

		vim.diagnostic.open_float(nil, {
			focusable = false, -- 自動表示は入力を邪魔しないように
			close_events = { "CursorMoved", "InsertEnter", "FocusLost" },
			border = "rounded",
			source = "always",
		})
	end,
})

-- 2. <leader>e の設定を「確実に入れる設定」に書き換える
vim.keymap.set("n", "<leader>e", function()
	-- 手動で呼ぶ時は focusable = true にして、中に入る
	vim.diagnostic.open_float({
		focusable = true,
		border = "rounded",
		source = "always",
	})
end, { desc = "Focus diagnostic window" })

-- which-keyの設定（キーマップ競合を抑制）
if pcall(require, "which-key") then
	require("which-key").setup({
		ignore_missing = true, -- 競合するキーマップを無視
		triggers_nowait = true,
	})
end
