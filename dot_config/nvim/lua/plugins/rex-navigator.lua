return {
  {
    "baggiponte/rex-navigator.nvim",
    lazy = true,
    cond = function()
      return vim.env.REX_BLOCK ~= nil and vim.env.REX_BLOCK ~= ""
        and (vim.env.TMUX == nil or vim.env.TMUX == "")
    end,
  },
}
