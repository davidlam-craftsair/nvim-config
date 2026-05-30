return {
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      -- ensure that we python, lua language server, typescript server, java server and jsva test language server
      require("mason-lspconfig").setup({
        ensure_installed = { "pyright", "lua_ls", "ts_ls", "jdtls" }, -- Python LSP
      })
    end,
  },
  -- LSP support
  {
  "neovim/nvim-lspconfig",
  config = function()

    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    vim.lsp.config("pyright",{
                              capabilities = capabilities,
                              settings = {
                                python = {
                                  pythonPath = vim.fn.exepath("python"),
                                },
                              },
    })

    vim.lsp.enable('pyright')
    

    -- setup the lua and typscript server
    vim.lsp.config("lua_ls", {
                              capabilities = capabilities,
                              settings = {
                                Lua = {
                                  diagnostics = {
                                    disable = { "unused-function" },
                                        },
                                      },
                            },
                    })
    vim.lsp.enable("lua_ls")

    vim.lsp.config("ts_ls", {settings={}})
    vim.lsp.enable("ts_ls")

    -- vim.lsp.config("jdtls", {})
    -- vim.lsp.enable("jdtls")

    -- Set vim motion for <Space> + c + h to show code documentation about the cursor is currently over if available
    vim.keymap.set("n", "<leader>ch", vim.lsp.buf.hover, { desc = "[C]ode [H]over Documentation"})
    -- Set vim motion for <Space> + c + d to go where the code/varaible udner the cursor was defined
    vim.keymap.set("n", "<leader>cd", vim.lsp.buf.definition, { desc = "[C]ode Goto [D]efinition"})
    -- Set vim motion for <Space> + c + a to display code action suggestions for code diagnostics in both normal and visual mode
    vim.keymap.set({"n", "v"}, "<leader>ca", vim.lsp.buf.code_action, { desc = "[C]ode [A]ction"})
    -- Set vim motion for <Space> + c + r to display display references to the code under the cursor
    vim.keymap.set("n", "<leader>cr", require("telescope.builtin").lsp_references, { desc = "[C]ode Goto [R]eferences"})

  end,
  },
  -- LSP installer
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },

  -- mason nvim dap utilizes mason to automatically ensure debug adapters you want installed are installed
  {
    "jay-babu/mason-nvim-dap.nvim",
    config = function()
      -- ensure the java debug adapter is installed
      require("mason-nvim-dap").setup({
        ensure_installed = {"java-debug-adapter","java-test"}
      })
    end
  },
  -- utility plugin for configuring the java language server
  {
    "mfussenegger/nvim-jdtls",
    dependencies = {
      "mfussenegger/nvim-dap",
    }
  },
}
