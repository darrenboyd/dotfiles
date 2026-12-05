-- nvim-lint feeds markdownlint-cli2 via stdin, which skips config discovery,
-- so point it and the conform fixer at the global config explicitly.
local config = vim.fn.expand("~/.markdownlint-cli2.yaml")
local whitespace_config = vim.fn.stdpath("config") .. "/markdownlint-whitespace.yaml"

return {
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function()
      local lint = require("lint")
      lint.linters["markdownlint-cli2"].args = { "--config", config, "-" }
      -- Style findings: signs and underlines, with the message shown only on the cursor line.
      vim.diagnostic.config({ virtual_text = { current_line = true } }, lint.get_namespace("markdownlint-cli2"))
    end,
  },
  {
    -- Full fix is manual only (<leader>cf): format-on-save is off for markdown, see config/autocmds.lua.
    -- markdown_whitespace runs on save in edit mode (lua/util/markdown_mode.lua).
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters = {
        ["markdownlint-cli2"] = { prepend_args = { "--config", config } },
        markdown_whitespace = {
          inherit = "markdownlint-cli2",
          prepend_args = { "--config", whitespace_config },
        },
      },
    },
  },
}
