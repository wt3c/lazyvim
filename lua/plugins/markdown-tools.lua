-- ~/.config/nvim/lua/plugins/markdown-tools.lua
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        marksman = {},
      },
    },
  },

  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        markdown = { "markdownlint-cli2" },
      },
      linters = {
        ["markdownlint-cli2"] = {
          -- Config do repo ou, sem ele, o global (line_length: 120, tables: false): config/markdownlint.lua.
          -- --no-globs evita que a chave "globs" do config vire uma busca de arquivos no repo inteiro em vez
          -- de lint do stdin (-).
          prepend_args = {
            "--config",
            function()
              return require("config.markdownlint").config(vim.api.nvim_buf_get_name(0))
            end,
            "--no-globs",
          },
          -- Extensão do LazyVim, avaliada logo antes do try_lint do mesmo buffer: pula os arquivos nos
          -- `ignores` do repo e aponta o cwd (o nvim-lint só aceita cwd fixo) para a pasta do config, porque o
          -- markdownlint-cli2 também lê o config do cwd.
          condition = function(ctx)
            local markdownlint = require("config.markdownlint")
            require("lint").linters["markdownlint-cli2"].cwd = markdownlint.cwd(ctx.filename)
            return not markdownlint.ignored(ctx.filename)
          end,
        },
      },
    },
  },
}
