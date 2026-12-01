-- ~/.config/nvim/lua/plugins/formatting.lua
-- Global formatting configuration with line-length = 120 for all languages

-- Prefere o ruff do venv ativo ou do projeto do buffer; cai no Mason/PATH como fallback.
-- Garante que a versão do ruff usada seja a mesma do projeto (pyproject.toml).
local function find_ruff(_, ctx)
  return require("config.python").executable("ruff", ctx.buf) or "ruff"
end

-- Web e markdown seguem o estilo do PyCharm (config/jetbrains_format.lua) quando o projeto não tem config de
-- Prettier; com config de Prettier (padrão do time) ou sem PyCharm instalado, usam o Prettier.
local jetbrains_format = require("config.jetbrains_format")

local function pycharm_or(fallback)
  return function(bufnr)
    return jetbrains_format.applies(bufnr) and { "jetbrains" } or fallback
  end
end

return {
  {
    "stevearc/conform.nvim",
    init = function()
      jetbrains_format.setup()
    end,
    opts = {
      formatters_by_ft = {
        python = { "ruff_format", "ruff_organize_imports" },
        rust = { "rustfmt" },
        lua = { "stylua" },
        toml = { "taplo" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        fish = { "fish_indent" },
        json = pycharm_or({ "prettier" }),
        jsonc = pycharm_or({ "prettier" }),
        yaml = pycharm_or({ "prettier" }),
        javascript = pycharm_or({ "prettier" }),
        typescript = pycharm_or({ "prettier" }),
        javascriptreact = pycharm_or({ "prettier" }),
        typescriptreact = pycharm_or({ "prettier" }),
        vue = pycharm_or({ "prettier" }),
        html = pycharm_or({ "prettier" }),
        css = pycharm_or({ "prettier" }),
        scss = pycharm_or({ "prettier" }),
        markdown = pycharm_or({ "prettier", "md_table_sep" }),
      },
      formatters = {
        jetbrains = jetbrains_format.formatter(),
        ruff_format = { command = find_ruff },
        ruff_organize_imports = { command = find_ruff },
        stylua = {
          prepend_args = { "--column-width", "120" },
        },
        prettier = {
          prepend_args = function(_, ctx)
            local args = { "--print-width", "120" }
            if ctx.filename:match("%.md$") then
              vim.list_extend(args, { "--prose-wrap", "always" })
            end
            return args
          end,
        },
        shfmt = {
          prepend_args = { "-i", "2", "-bn", "-ci", "-sr" },
        },
        -- Convert table separator rows to match PyCharm style:
        -- | --- | --- |  →  |---|---|  (spaces become dashes, same column width)
        -- Skips lines inside ``` / ~~~ fenced code blocks and lines with : (alignment markers).
        md_table_sep = {
          command = "awk",
          args = {
            [[/^```/ || /^~~~/ { in_code = !in_code } !in_code && /^\|( *-+ *\|)+$/ { gsub(/ /, "-") } { print }]],
          },
          stdin = true,
        },
      },
    },
  },
}
