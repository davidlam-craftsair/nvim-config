return {
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      -- setup gitsigns with default properties
      -- set a vim motion to <Space> + g + h to preview changes to the file under the cursor in normal mode
      vim.keymap.set('n', "<leader>gh",":Gitsigns preview_hunk<CR>", { desc="[G]it Preview [H]unk" })
    end
  },

  {
    "tpope/vim-fugitive",
    config = function()
      -- Set a vim motion to <Space> + g + <Shift>A to all files changed to the staging area
      vim.keymap.set("n", "<leader>gA", ":Git add .<cr>", { desc = "[G]it [A]dd All"})
      -- Set a vim motion to <Space> + g + a to current file and changes to the staging area
      vim.keymap.set("n", "<leader>ga", ":Git add", { desc = "[G]it [A]dd"})
      -- Set a vim motion to <Space> + g + c to commit the current changes 
      vim.keymap.set("n", "<leader>gc", ":Git commit", { desc = "[G]it [C]ommit"})
      -- Set a vim motion to <Space> + g + p to push the commited changes to the remote repository 
      vim.keymap.set("n", "<leader>gp", ":Git! push", { desc = "[G]it [p]ush"})
    end

  }
}
