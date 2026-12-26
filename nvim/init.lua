local vim_options = vim.fn.stdpath("config") .. "/options.vim"
vim.cmd.source(vim_options)

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out, "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Set <space> as the leader key
-- See `:help mapleader`
-- NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = " "

-- [[ Setting options ]] See `:h vim.o`
-- NOTE: You can change these options as you wish!
-- For more options, you can see `:help option-list`
-- To see documentation for an option, you can use `:h 'optionname'`, for example `:h 'number'`
-- (Note the single quotes)

-- Print the line number in front of each line
vim.o.number = true

-- Use relative line numbers, so that it is easier to jump with j, k. This will affect the 'number'
-- option above, see `:h number_relativenumber`
vim.o.relativenumber = true

-- Sync clipboard between OS and Neovim. Schedule the setting after `UiEnter` because it can
-- increase startup-time. Remove this option if you want your OS clipboard to remain independent.
-- See `:help 'clipboard'`
vim.api.nvim_create_autocmd("UIEnter", {
	callback = function()
		vim.o.clipboard = "unnamedplus"
	end,
})

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.o.ignorecase = true
vim.o.smartcase = true

-- Highlight the line where the cursor is on
vim.o.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.o.scrolloff = 10

-- Show <tab> and trailing spaces
vim.o.list = true

-- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s) See `:help 'confirm'`
vim.o.confirm = true

-- disable soft wrap
vim.opt.wrap = false

-- [[ Basic Autocommands ]].
-- See `:h lua-guide-autocommands`, `:h autocmd`, `:h nvim_create_autocmd()`

-- Highlight when yanking (copying) text.
-- Try it with `yap` in normal mode. See `:h vim.hl.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	callback = function()
		vim.hl.on_yank()
	end,
})

-- [[ Create user commands ]]
-- See `:h nvim_create_user_command()` and `:h user-commands`

-- Create a command `:GitBlameLine` that print the git blame for the current line
vim.api.nvim_create_user_command("GitBlameLine", function()
	local line_number = vim.fn.line(".") -- Get the current line number. See `:h line()`
	local filename = vim.api.nvim_buf_get_name(0)
	print(vim.fn.system({ "git", "blame", "-L", line_number .. ",+1", filename }))
end, { desc = "Print the git blame for the current line" })

-- [[ Add optional packages ]]
-- Nvim comes bundled with a set of packages that are not enabled by
-- default. You can enable any of them by using the `:packadd` command.

-- For example, to add the "nohlsearch" package to automatically turn off search highlighting after
-- 'updatetime' and when going to insert mode
vim.cmd("packadd! nohlsearch")

vim.o.expandtab = true
vim.o.smartindent = true
vim.o.tabstop = 4
vim.o.shiftwidth = 4

-- Setup lazy.nvim
require("lazy").setup({
	spec = {
		--		{
		--			"catppuccin/nvim",
		--			name = "catppuccin",
		--			priority = 1000,
		--			config = function()
		--				require("catppuccin").setup({
		--					flavour = "mocha", -- latte, frappe, macchiato, mocha
		--				})
		--				vim.cmd.colorscheme("catppuccin")
		--			end,
		--		},
		{
			"ellisonleao/gruvbox.nvim",
			priority = 1000,
			config = function()
				require("gruvbox").setup({
					overrides = {
						Comment = { fg = "#ff79c6", italic = true },
					},
				})
			end,
		},
		{ "akinsho/bufferline.nvim", version = "*", dependencies = "nvim-tree/nvim-web-devicons" },
		{
			"windwp/nvim-autopairs",
			opts = {},
		},
		{
			"folke/zen-mode.nvim",
			opts = {
				-- your configuration comes here
				-- or leave it empty to use the default settings
				-- refer to the configuration section below
			},
		},
		{
			"RRethy/vim-illuminate",
			config = function()
				require("illuminate").configure()
			end,
		},
		{
			"nvim-lualine/lualine.nvim",
			dependencies = { "nvim-tree/nvim-web-devicons" },
			config = function()
				-- start lualine with default config
				require("lualine").setup({})
			end,
		},
		{ "tpope/vim-sleuth" },
		{
			"nvim-telescope/telescope.nvim",
			dependencies = { "nvim-lua/plenary.nvim" },
			config = function()
				require("telescope").setup({
					defaults = {
						vimgrep_arguments = {
							"rg",
							"--color=never",
							"--no-heading",
							"--with-filename",
							"--line-number",
							"--column",
							"--smart-case",
							"--hidden",
							"--no-ignore-vcs",

							-- Exclude some patterns from search
							"--glob=!**/.git/*",
							"--glob=!**/.idea/*",
							"--glob=!**/.vscode/*",
							"--glob=!**/build/*",
							"--glob=!**/dist/*",
							"--glob=!**/target/*",
							"--glob=!**/yarn.lock",
							"--glob=!**/package-lock.json",
							"--glob=!**/Cargo.lock",
						},
					},
					pickers = {
						find_files = {
							theme = "dropdown",
							hidden = true,
							find_command = {
								"rg",
								"--files",
								"--hidden",
								"--no-ignore-vcs",
								"--glob=!**/.git/*",
								"--glob=!**/.idea/*",
								"--glob=!**/.vscode/*",
								"--glob=!**/build/*",
								"--glob=!**/dist/*",
								"--glob=!**/target/*",
								"--glob=!**/yarn.lock",
								"--glob=!**/package-lock.json",
								"--glob=!**/Cargo.lock",
							},
						},
						live_grep = {
							theme = "dropdown",
						},
						buffers = {
							theme = "dropdown",
						},
						help_tags = {
							theme = "dropdown",
						},
						lsp_workspace_symbols = {
							theme = "dropdown",
						},
					},
				})
			end,
		},
		{
			"kylechui/nvim-surround",
			version = "^4.0.0", -- Use for stability; omit to use `main` branch for the latest features
			event = "VeryLazy",
			-- Optional: See `:h nvim-surround.configuration` and `:h nvim-surround.setup` for details
			-- config = function()
			--     require("nvim-surround").setup({
			--         -- Put your configuration here
			--     })
			-- end
		},
		{
			"folke/which-key.nvim",
			event = "VeryLazy",
			opts = {
				spec = {
					{ "<leader>b", group = "Buffers" },
					{ "<leader>bd", group = "Delete buffers" },
					{ "<leader>c", group = "Code" },
					{ "<leader>d", group = "Diagnostics" },
					{ "<leader>f", group = "Find" },
					{ "<leader>q", group = "Sessions and quickfix" },
					{ "<leader>s", group = "Settings" },
					{ "<leader>x", group = "Trouble" },
					{ "<leader>z", group = "Debug" },
				},
			},
		},
		{ "lewis6991/gitsigns.nvim" },
		{
			"folke/trouble.nvim",
			opts = {}, -- for default options, refer to the configuration section for custom setup.
			cmd = "Trouble",
			keys = {
				{
					"<leader>xx",
					"<cmd>Trouble diagnostics toggle<cr>",
					desc = "Diagnostics (Trouble)",
				},
				{
					"<leader>xX",
					"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
					desc = "Buffer Diagnostics (Trouble)",
				},
				{
					"<leader>cs",
					"<cmd>Trouble symbols toggle focus=false<cr>",
					desc = "Symbols (Trouble)",
				},
				{
					"<leader>cl",
					"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
					desc = "LSP Definitions / references / ... (Trouble)",
				},
				{
					"<leader>xL",
					"<cmd>Trouble loclist toggle<cr>",
					desc = "Location List (Trouble)",
				},
				{
					"<leader>xQ",
					"<cmd>Trouble qflist toggle<cr>",
					desc = "Quickfix List (Trouble)",
				},
			},
		},
		-- Lua
		{
			"folke/persistence.nvim",
			event = "BufReadPre", -- this will only start session saving when an actual file was opened
			opts = {
				-- add any custom options here
			},
		},
		--    {
		--      "github/copilot.vim"
		--    },
		--    {
		--      "CopilotC-Nvim/CopilotChat.nvim",
		--      dependencies = {
		--        { "nvim-lua/plenary.nvim", branch = "master" },
		--      },
		--      opts = {
		--        {
		--          model = 'gpt-4.1',           -- AI model to use
		--          temperature = 0.1,           -- Lower = focused, higher = creative
		--          window = {
		--            layout = 'vertical',       -- 'vertical', 'horizontal', 'float'
		--            width = 0.5,              -- 50% of screen width
		--          },
		--          auto_insert_mode = true,     -- Enter insert mode when opening
		--        }
		--      },
		--    },
		{
			"mbbill/undotree",
		},
		{
			"tpope/vim-fugitive",
		},
		{
			"stevearc/oil.nvim",
			---@module 'oil'
			---@type oil.SetupOpts
			opts = {},
			-- Optional dependencies
			dependencies = { { "nvim-mini/mini.icons", opts = {} } },
			-- dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
			-- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.
			lazy = false,
		},
		{
			"hrsh7th/nvim-cmp",
			dependencies = {
				"hrsh7th/cmp-nvim-lsp",
				"hrsh7th/cmp-buffer",
				"hrsh7th/cmp-path",
				"hrsh7th/cmp-cmdline",
				"L3MON4D3/LuaSnip",
				"saadparwaiz1/cmp_luasnip",
			},

			config = function()
				local cmp = require("cmp")
				local cmp_lsp = require("cmp_nvim_lsp")
				local capabilities = vim.tbl_deep_extend(
					"force",
					{},
					vim.lsp.protocol.make_client_capabilities(),
					cmp_lsp.default_capabilities()
				)
				vim.lsp.config("*", {
					capabilities = capabilities,
				})

				local cmp_select = { behavior = cmp.SelectBehavior.Select }

				cmp.setup({
					snippet = {
						expand = function(args)
							require("luasnip").lsp_expand(args.body)
						end,
					},
					mapping = cmp.mapping.preset.insert({
						["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
						["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
						["<C-d>"] = cmp.mapping.scroll_docs(-4),
						["<C-f>"] = cmp.mapping.scroll_docs(4),
						["<C-y>"] = cmp.mapping.confirm({ select = true }),
						["<C-Space>"] = cmp.mapping.complete(),
						["<C-e>"] = cmp.mapping.abort(),
						["<CR>"] = cmp.mapping.confirm({
							behavior = cmp.ConfirmBehavior.Replace,
							select = true,
						}),
						["<Tab>"] = cmp.mapping(function(fallback)
							local luasnip = require("luasnip")
							if cmp.visible() then
								cmp.select_next_item()
							elseif luasnip.expand_or_jumpable() then
								luasnip.expand_or_jump()
							else
								fallback()
							end
						end, { "i", "s" }),
						["<S-Tab>"] = cmp.mapping(function(fallback)
							local luasnip = require("luasnip")
							if cmp.visible() then
								cmp.select_prev_item()
							elseif luasnip.jumpable(-1) then
								luasnip.jump(-1)
							else
								fallback()
							end
						end, { "i", "s" }),
					}),
					sources = cmp.config.sources({
						{ name = "nvim_lsp" },
						{ name = "luasnip" },
						{ name = "path" },
					}, {
						{ name = "buffer" },
					}),
				})

				cmp.setup.cmdline(":", {
					mapping = cmp.mapping.preset.cmdline(),
					sources = cmp.config.sources({
						{ name = "path" },
					}, {
						{ name = "cmdline" },
					}),
				})

				cmp.setup.cmdline({ "/", "?" }, {
					mapping = cmp.mapping.preset.cmdline(),
					sources = {
						{ name = "buffer" },
					},
				})

				vim.diagnostic.config({
					virtual_text = true,
					float = {
						focusable = false,
						style = "minimal",
						border = "rounded",
						source = true,
						header = "",
						prefix = "",
					},
				})
			end,
		},
		{
			"stevearc/conform.nvim",
			opts = {},
			config = function()
				require("conform").setup({
					formatters_by_ft = {
						lua = { "stylua" },
						python = { "isort", "black" },
						rust = { "rustfmt" },
						javascript = { "prettier" },
						javascriptreact = { "prettier" },
						typescript = { "prettier" },
						typescriptreact = { "prettier" },
						json = { "prettier" },
						jsonc = { "prettier" },
						css = { "prettier" },
						scss = { "prettier" },
						html = { "prettier" },
						yaml = { "prettier" },
						markdown = { "prettier" },
					},
					format_on_save = {
						-- These options will be passed to conform.format()
						timeout_ms = 500,
						lsp_format = "fallback",
					},
				})
			end,
		},
		{
			"chentoast/marks.nvim",
			event = "VeryLazy",
			opts = {},
		},
		--    {
		--      "nvim-neo-tree/neo-tree.nvim",
		--      branch = "v3.x",
		--      dependencies = {
		--        "nvim-lua/plenary.nvim",
		--        "MunifTanjim/nui.nvim",
		--        "nvim-tree/nvim-web-devicons", -- optional, but recommended
		--      },
		--      lazy = false, -- neo-tree will lazily load itself
		--    },
		{
			"rcarriga/nvim-dap-ui",
			dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
		},
		{
			"folke/todo-comments.nvim",
			dependencies = { "nvim-lua/plenary.nvim" },
			opts = {
				-- your configuration comes here
				-- or leave it empty to use the default settings
				-- refer to the configuration section below
			},
		},
		{
			"stevearc/aerial.nvim",
			opts = {},
			-- Optional dependencies
			dependencies = {
				"nvim-treesitter/nvim-treesitter",
				"nvim-tree/nvim-web-devicons",
			},
			config = function()
				require("aerial").setup({
					-- optionally use on_attach to set keymaps when aerial has attached to a buffer
					on_attach = function(bufnr)
						-- Jump forwards/backwards with '{' and '}'
						vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr, desc = "Previous symbol" })
						vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr, desc = "Next symbol" })
					end,
				})
				-- You probably also want to set a keymap to toggle aerial
				vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>", { desc = "Toggle symbol outline" })
			end,
		},
		checker = { enabled = false },
	},
})

require("gitsigns").setup({
	signs = {
		add = { text = "┃" },
		change = { text = "┃" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
		untracked = { text = "┆" },
	},
	signs_staged = {
		add = { text = "┃" },
		change = { text = "┃" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
		untracked = { text = "┆" },
	},
	signs_staged_enable = true,
	signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
	numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
	linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
	word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
	watch_gitdir = {
		follow_files = true,
	},
	auto_attach = true,
	attach_to_untracked = false,
	current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
	current_line_blame_opts = {
		virt_text = true,
		virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
		delay = 1000,
		ignore_whitespace = false,
		virt_text_priority = 100,
		use_focus = true,
	},
	current_line_blame_formatter = "<author>, <author_time:%R> - <summary>",
	sign_priority = 6,
	update_debounce = 100,
	status_formatter = nil, -- Use default
	max_file_length = 40000, -- Disable if file is longer than this (in lines)
	preview_config = {
		-- Options passed to nvim_open_win
		style = "minimal",
		relative = "cursor",
		row = 0,
		col = 1,
	},
})

vim.lsp.config("eslint", {
	cmd = { "vscode-eslint-language-server", "--stdio" },
	filetypes = {
		"javascript",
		"javascriptreact",
		"javascript.jsx",
		"typescript",
		"typescriptreact",
		"typescript.tsx",
		"vue",
		"svelte",
		"astro",
	},
	root_markers = {
		"eslint.config.js",
		"eslint.config.mjs",
		"eslint.config.cjs",
		"eslint.config.ts",
		"eslint.config.mts",
		"eslint.config.cts",
		".eslintrc",
		".eslintrc.js",
		".eslintrc.cjs",
		".eslintrc.json",
		".eslintrc.yaml",
		".eslintrc.yml",
		"package.json",
		".git",
	},
	before_init = function(_, config)
		local root_dir = config.root_dir
		if not root_dir then
			return
		end

		config.settings = config.settings or {}
		config.settings.workspaceFolder = {
			uri = vim.uri_from_fname(root_dir),
			name = vim.fn.fnamemodify(root_dir, ":t"),
		}
	end,
	settings = {
		validate = "on",
		packageManager = "npm",
		nodePath = vim.NIL,
		useESLintClass = false,
		experimental = { useFlatConfig = false },
		codeAction = {
			disableRuleComment = { enable = true, location = "separateLine" },
			showDocumentation = { enable = true },
		},
		codeActionOnSave = { enable = false, mode = "all" },
		format = false,
		quiet = false,
		onIgnoredFiles = "off",
		options = vim.empty_dict(),
		rulesCustomizations = {},
		run = "onType",
		problems = { shortenToSingleLine = false },
		workingDirectory = { mode = "auto" },
	},
})

vim.lsp.config("rust_analyzer", {
	filetypes = { "rust" },
	cmd = { "rust-analyzer" },
	settings = {
		["rust-analyzer"] = {
			checkOnSave = true,
			check = {
				command = "clippy",
			},
			diagnostics = {
				enable = true,
			},
			trace = {
				server = "off",
			},
		},
	},
})

vim.lsp.config("ts_ls", {
	filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
	cmd = { "typescript-language-server", "--stdio" },
	init_options = {
		preferences = {
			importModuleSpecifierPreference = "non-relative",
		},
	},
})

vim.lsp.config("lua_ls", {
	on_init = function(client)
		if client.workspace_folders then
			local path = client.workspace_folders[1].name
			if
				path ~= vim.fn.stdpath("config")
				and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
			then
				return
			end
		end

		client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
			runtime = {
				-- Tell the language server which version of Lua you're using (most
				-- likely LuaJIT in the case of Neovim)
				version = "LuaJIT",
				-- Tell the language server how to find Lua modules same way as Neovim
				-- (see `:h lua-module-load`)
				path = {
					"lua/?.lua",
					"lua/?/init.lua",
				},
			},
			-- Make the server aware of Neovim runtime files
			workspace = {
				checkThirdParty = false,
				library = {
					vim.env.VIMRUNTIME,
					-- Depending on the usage, you might want to add additional paths
					-- here.
					-- '${3rd}/luv/library'
					-- '${3rd}/busted/library'
				},
				-- Or pull in all of 'runtimepath'.
				-- NOTE: this is a lot slower and will cause issues when working on
				-- your own configuration.
				-- See https://github.com/neovim/nvim-lspconfig/issues/3189
				-- library = {
				--   vim.api.nvim_get_runtime_file('', true),
				-- }
			},
		})
	end,
	settings = {
		Lua = {},
	},
})

vim.lsp.enable("eslint")
vim.lsp.enable("rust_analyzer")
vim.lsp.enable("ts_ls")
vim.lsp.enable("lua_ls")

vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.colorcolumn = "100"

-- Use <Esc> to exit terminal mode
vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Map <A-j>, <A-k>, <A-h>, <A-l> to navigate between windows in any modes
vim.keymap.set({ "t", "i" }, "<A-h>", "<C-\\><C-n><C-w>h", { desc = "Focus left window" })
vim.keymap.set({ "t", "i" }, "<A-j>", "<C-\\><C-n><C-w>j", { desc = "Focus lower window" })
vim.keymap.set({ "t", "i" }, "<A-k>", "<C-\\><C-n><C-w>k", { desc = "Focus upper window" })
vim.keymap.set({ "t", "i" }, "<A-l>", "<C-\\><C-n><C-w>l", { desc = "Focus right window" })
vim.keymap.set({ "n" }, "<A-h>", "<C-w>h", { desc = "Focus left window" })
vim.keymap.set({ "n" }, "<A-j>", "<C-w>j", { desc = "Focus lower window" })
vim.keymap.set({ "n" }, "<A-k>", "<C-w>k", { desc = "Focus upper window" })
vim.keymap.set({ "n" }, "<A-l>", "<C-w>l", { desc = "Focus right window" })

vim.keymap.set("n", "<C-n>", "<cmd>:noh<cr>", { desc = "Remove search highlight" })

-- Disable arrow keys in normal mode
vim.keymap.set("n", "<left>", '<cmd>echo "Use h to move!!"<CR>', { desc = "Use h to move left" })
vim.keymap.set("n", "<right>", '<cmd>echo "Use l to move!!"<CR>', { desc = "Use l to move right" })
vim.keymap.set("n", "<up>", '<cmd>echo "Use k to move!!"<CR>', { desc = "Use k to move up" })
vim.keymap.set("n", "<down>", '<cmd>echo "Use j to move!!"<CR>', { desc = "Use j to move down" })

-- Diagnostic keymap
vim.keymap.set("n", "<leader>df", "<cmd>lua vim.diagnostic.open_float()<cr>", { desc = "Show diagnostics" })
vim.keymap.set("n", "<leader>dn", "<cmd>lua vim.diagnostic.goto_next()<cr>", { desc = "Next diagnostic" })
vim.keymap.set("n", "<leader>dp", "<cmd>lua vim.diagnostic.goto_prev()<cr>", { desc = "Previous diagnostic" })
vim.keymap.set("n", "<leader>dr", "<cmd>lua vim.diagnostic.reset()<cr>", { desc = "Clear diagnostics" })

local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Search file contents" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Find help tags" })
vim.keymap.set("n", "<leader>fs", builtin.lsp_workspace_symbols, { desc = "Find workspace symbols" })

vim.keymap.set("n", "<leader>bl", "<cmd>buffers<cr>", { desc = "List buffers" })
vim.keymap.set("n", "<leader>bn", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>bdo", "<cmd>%bd|e#<cr>", { desc = "Delete other buffers" })
vim.keymap.set("n", "<leader>bdc", "<cmd>bd<cr>", { desc = "Delete current buffer" })

vim.keymap.set("n", "<leader>sb", "<cmd>set scb!<cr>", { desc = "Toggle scrollbind" })

vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "Toggle undo tree" })

vim.keymap.set("n", "<leader>g", "<cmd>Git<cr>", { desc = "Git status" })
vim.keymap.set("n", "<A-1>", "<cmd>Oil<cr>", { desc = "Open file explorer" })
vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })

vim.keymap.set(
	"n",
	"<leader>m",
	"<cmd>set tabstop=2<cr><bar><cmd>set shiftwidth=2<CR>",
	{ desc = "Set two-space indentation" }
)
vim.keymap.set("n", "<C-a>", "ggVG", { desc = "Select all" })

vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, { desc = "Rename symbol" })

vim.keymap.set("n", "<leader>qn", "<cmd>cn<cr>", { desc = "Next quickfix item" })
vim.keymap.set("n", "<leader>qp", "<cmd>cp<cr>", { desc = "Previous quickfix item" })

local dap = require("dap")
dap.adapters["rust-gdb"] = {
	type = "executable",
	command = "rust-gdb",
	args = { "--interpreter=dap", "--eval-command", "set print pretty on" },
}

dap.configurations.rust = {
	{
		name = "Launch",
		type = "rust-gdb",
		request = "launch",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
		end,
		args = {}, -- provide arguments if needed
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = false,
	},
	{
		name = "Select and attach to process",
		type = "rust-gdb",
		request = "attach",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
		end,
		pid = function()
			local name = vim.fn.input("Executable name (filter): ")
			return require("dap.utils").pick_process({ filter = name })
		end,
		cwd = "${workspaceFolder}",
	},
	{
		name = "Attach to gdbserver :1234",
		type = "rust-gdb",
		request = "attach",
		target = "localhost:1234",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
	},
}

vim.keymap.set("n", "<F5>", function()
	require("dap").continue()
end, { desc = "Start or continue debugging" })
vim.keymap.set("n", "<F6>", function()
	require("dap").step_over()
end, { desc = "Step over" })
vim.keymap.set("n", "<F7>", function()
	require("dap").step_into()
end, { desc = "Step into" })
vim.keymap.set("n", "<F8", function()
	require("dap").step_out()
end, { desc = "Step out" })
vim.keymap.set("n", "<Leader>zb", function()
	require("dap").toggle_breakpoint()
end, { desc = "Toggle breakpoint" })
vim.keymap.set("n", "<Leader>zB", function()
	require("dap").set_breakpoint()
end, { desc = "Set breakpoint" })
vim.keymap.set("n", "<Leader>zp", function()
	require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
end, { desc = "Set logpoint" })
vim.keymap.set("n", "<Leader>zr", function()
	require("dap").repl.open()
end, { desc = "Open debug REPL" })
vim.keymap.set("n", "<Leader>zl", function()
	require("dap").run_last()
end, { desc = "Run last debug session" })
vim.keymap.set({ "n", "v" }, "<Leader>zh", function()
	require("dap.ui.widgets").hover()
end, { desc = "Inspect expression" })
vim.keymap.set({ "n", "v" }, "<Leader>zp", function()
	require("dap.ui.widgets").preview()
end, { desc = "Preview expression" })
vim.keymap.set("n", "<Leader>zf", function()
	local widgets = require("dap.ui.widgets")
	widgets.centered_float(widgets.frames)
end, { desc = "Show stack frames" })
vim.keymap.set("n", "<Leader>zs", function()
	local widgets = require("dap.ui.widgets")
	widgets.centered_float(widgets.scopes)
end, { desc = "Show scopes" })

require("dapui").setup()

local dapui = require("dapui")
dap.listeners.before.attach.dapui_config = function()
	dapui.open()
end
dap.listeners.before.launch.dapui_config = function()
	dapui.open()
end
dap.listeners.before.event_terminated.dapui_config = function()
	dapui.close()
end
dap.listeners.before.event_exited.dapui_config = function()
	dapui.close()
end

-- vim.g.neovide_fullscreen = true
vim.o.guifont = "Hack Nerd Font:h9"

vim.api.nvim_create_autocmd("FileType", {
	pattern = "rust",
	callback = function()
		vim.opt_local.makeprg = "cargo clippy --all-targets --message-format=short -- -D warnings"
		vim.opt_local.errorformat = "%f:%l:%c: %t%*[^:]:%m"
	end,
})

-- src: https://github.com/neovide/neovide/discussions/2301#discussioncomment-8223203
if vim.g.neovide then
	vim.keymap.set(
		{ "n", "v" },
		"<C-+>",
		":lua vim.g.neovide_scale_factor = vim.g.neovide_scale_factor + 0.1<CR>",
		{ desc = "Increase font scale" }
	)
	vim.keymap.set(
		{ "n", "v" },
		"<C-->",
		":lua vim.g.neovide_scale_factor = vim.g.neovide_scale_factor - 0.1<CR>",
		{ desc = "Decrease font scale" }
	)
	vim.keymap.set({ "n", "v" }, "<C-0>", ":lua vim.g.neovide_scale_factor = 1<CR>", { desc = "Reset font scale" })
end

vim.api.nvim_create_user_command("Scratch", function(opts)
	vim.cmd("enew")
	vim.bo.buftype = "nofile"
	vim.bo.bufhidden = "hide"
	vim.bo.swapfile = false
	vim.bo.buflisted = true
	vim.api.nvim_buf_set_name(0, opts.args ~= "" and opts.args or "Scratch")
end, { nargs = "?" })

vim.o.foldmethod = "indent"
vim.o.foldcolumn = "1"
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldenable = true

vim.keymap.set("x", "p", "P", { desc = "Paste without replacing register" })

-- load the session for the current directory
vim.keymap.set("n", "<leader>qs", function()
	require("persistence").load()
end, { desc = "Restore current directory session" })

-- select a session to load
vim.keymap.set("n", "<leader>qS", function()
	require("persistence").select()
end, { desc = "Select session" })

-- load the last session
vim.keymap.set("n", "<leader>ql", function()
	require("persistence").load({ last = true })
end, { desc = "Restore last session" })

-- stop Persistence => session won't be saved on exit
vim.keymap.set("n", "<leader>qd", function()
	require("persistence").stop()
end, { desc = "Disable session saving" })

-- code action shortcut for easier imports
vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })

-- fix nvim loses track of coloring in large files
vim.api.nvim_create_autocmd("Syntax", {
	pattern = "rust",
	callback = function()
		vim.cmd("syntax sync fromstart")
	end,
})
vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI", "TextChangedP" }, {
	pattern = "*.rs",
	callback = function()
		vim.cmd("syntax sync fromstart")
	end,
})

vim.o.background = "dark" -- or "light" for light mode
vim.cmd([[colorscheme gruvbox]])

vim.opt.termguicolors = true
require("bufferline").setup({})
