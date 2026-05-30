return {
  "nvimtools/none-ls.nvim",
  dependencies = {
    "nvimtools/none-ls-extras.nvim",
  },
  config = function()
    local null_ls = require("null-ls")
    null_ls.setup({
      sources = {
        -- setup lua formatter
        null_ls.builtins.formatting.stylua,
        -- setup eslint linter for javascript
        require("none-ls.diagnostics.eslint_d"),
        -- setup prettier to format languages that are not lua
        null_ls.builtins.formatting.prettier
      }
    })
    -- setup a vim motion for <Space> + c + f to automatically format our code based on which language server is active
    vim.keymap.set("n", "<leader>cf", vim.lsp.buf.format, { desc = "[C]ode [F]ormat" })
  end
}
