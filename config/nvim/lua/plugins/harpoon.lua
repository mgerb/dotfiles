---@type table<integer, integer>
local terminals = {}

return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
	event = "VeryLazy",
	api = {
		-- Open the terminal buffer only if it hasn't been created yet
		---@param index integer
		---@param focus? boolean Focus an existing terminal unless false.
		---@return integer job_id
		goto_terminal = function(index, focus)
			local buf = terminals[index]
			if
				not buf
				or not vim.api.nvim_buf_is_loaded(buf)
				or vim.fn.jobwait({ vim.b[buf].terminal_job_id }, 0)[1] ~= -1
			then
				vim.cmd.enew()
				vim.cmd.terminal()
				buf = vim.api.nvim_get_current_buf()
				vim.bo[buf].bufhidden = "hide"
				terminals[index] = buf
			elseif focus ~= false then
				vim.api.nvim_set_current_buf(buf)
			end
			return vim.b[buf].terminal_job_id
		end,

		---@param name? string
		toggle_quick_menu = function(name)
			local harpoon = require("harpoon")
			local width = math.max(1, vim.api.nvim_win_get_width(0) - 40)
			harpoon.ui:toggle_quick_menu(harpoon:list(name), {
				title = name == "commands" and "Harpoon Commands" or "Harpoon",
				ui_max_width = width,
				ui_fallback_width = width,
				ui_width_ratio = 1,
			})
		end,
	},

	config = function()
		local harpoon = require("harpoon")
		local helpers = require("plugins.harpoon").api

		harpoon:setup({
			settings = { save_on_toggle = true },
			-- We have to define our own terminal command menu because it was removed in harpoon2
			commands = {
				---@param item { value: string }
				select = function(item)
					local answer = vim.fn.input("Terminal (1–9, default 1): ")
					local index = answer == "" and 1 or tonumber(answer)
					local job = helpers.goto_terminal(index, false)
					vim.api.nvim_chan_send(job, item.value .. "\n")
				end,
			},
		})
	end,
}
