return {
  "nvim-tree/nvim-tree.lua",
  config = function()
    vim.keymap.set('n', '<leader>e', "<cmd>NvimTreeToggle<CR>", {desc = "Toggle [E]xplorer"})
    vim.keymap.set('n', '<leader>E', "<cmd>NvimTreeFocus<CR>", {desc = "Focus [E]xplorer"})
    require("nvim-tree").setup({
      hijack_netrw = true,
      auto_reload_on_write = true,
    })
  end
}
