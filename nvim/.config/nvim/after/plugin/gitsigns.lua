require("gitsigns").setup({
	on_attach = function(bufnr)
		local gs = require("gitsigns")
		local function map(lhs, rhs)
			vim.keymap.set("n", lhs, rhs, { buffer = bufnr })
		end

		map("]h", function()
			gs.nav_hunk("next")
		end)
		map("[h", function()
			gs.nav_hunk("prev")
		end)
		map("<leader>hp", gs.preview_hunk)
		map("<leader>hr", gs.reset_hunk)
		map("<leader>hb", gs.blame_line)
	end,
})
