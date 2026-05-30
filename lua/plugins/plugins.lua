return {
  { "nvim-lualine/lualine.nvim" },
  { "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ':TSUpdate',
  },
  {
	  "svrana/neosolarized.nvim",
	  lazy = false,
	  priority = 1000,
	  config = function()
	    require("neosolarized").setup({
	      comment_italics = true,
	      background_set = false,
	    })
	    vim.cmd.colorscheme("neosolarized")
	  end,
	  dependencies = {
	    "tjdevries/colorbuddy.nvim",
	  },
  },
  {
    "tpope/vim-surround"
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/nvim-cmp",
    },
    config = function()
      require('nvim-autopairs').setup({
      check_ts = true,
      ts_config = {
        lua = { "string" },
        javascript = { "template_string" }
      }
      })

      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local cmp = require("cmp")

      -- Whenwever we accept a choice from an autocompletion, make sure that any pairs are automatically closed
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())

    end
  },
}

