return {
  "mfussenegger/nvim-dap",
  dependencies = {
    -- ui plugins to make debugging simpler
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio"
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")
    
    -- setup the dap ui with default configuration
    dapui.setup()

    -- setup an event listener for when the debugger is launched
    dap.listeners.before.luanch.dapui_config = function()
      -- when the debugger is launched open up the debug ui
      dapui.open()
    end
  
    -- set a vim motion for <Space> + d + t to toggle a breakpoint at the line where the cursor is currently on
    vim.keymap.set("n", "<leader>dt", dap.toggle_breakpoint, { desc = "[D]ebug [T]oggle Breakpoint" })
    
    -- set a vim motion for <Space> + d + s to start the debugger and launch the debugging ui 
    vim.keymap.set("n", "<leader>ds", dap.continue, { desc = "[D]ebug [S]tart" })

    -- set a vim motion for <Space> + d + c to close the debugging ui 
    vim.keymap.set("n", "<leader>ds", dap.continue, { desc = "[D]ebug [C]lose" })

  end
}
