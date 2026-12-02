-- ~/.config/nvim/lua/config/jetbrains_format.lua
-- Formatação no estilo do PyCharm (esquema "Default"): usa o formatador de linha de comando do próprio IDE
-- (`pycharm format`), o único jeito de reproduzir o resultado sem divergência — o Prettier quebra linhas
-- longas, troca aspas e não gera `[ main ]` no YAML, e os dois editores desfariam um ao outro.
--
-- Vale para web e markdown em projetos SEM config de Prettier; repos com Prettier mantêm o padrão do time.
-- A JVM leva ~8 s por chamada, então o save não formata de forma síncrona: o arquivo é gravado na hora e
-- reformatado/regravado em segundo plano (BufWritePost). Edição durante a formatação descarta o resultado.

local M = {}

M.filetypes = {
  "javascript",
  "javascriptreact",
  "typescript",
  "typescriptreact",
  "vue",
  "css",
  "scss",
  "html",
  "markdown",
  "yaml",
  "json",
  "jsonc",
}

local filetype_set = {}
for _, ft in ipairs(M.filetypes) do
  filetype_set[ft] = true
end

local prettier_configs = {
  ".prettierrc",
  ".prettierrc.json",
  ".prettierrc.json5",
  ".prettierrc.yaml",
  ".prettierrc.yml",
  ".prettierrc.toml",
  ".prettierrc.js",
  ".prettierrc.cjs",
  ".prettierrc.mjs",
  ".prettierrc.ts",
  "prettier.config.js",
  "prettier.config.cjs",
  "prettier.config.mjs",
  "prettier.config.ts",
}

--- Executável do PyCharm: `vim.g.jetbrains_formatter` (definitivo quando definido), `pycharm` no PATH ou o
--- script do Toolbox.
function M.command()
  local override = vim.g.jetbrains_formatter
  local candidates = override and { override }
    or { "pycharm", vim.fn.expand("~/.local/share/JetBrains/Toolbox/scripts/pycharm") }
  for _, candidate in ipairs(candidates) do
    if candidate and vim.fn.executable(candidate) == 1 then
      return candidate
    end
  end
  return nil
end

-- O projeto declara Prettier? Procura do arquivo até a raiz do repositório (.git), sem atravessá-la.
local function has_prettier_config(path)
  local dir = vim.fs.dirname(path)
  local root = vim.fs.root(path, ".git")
  local stop = root and vim.fs.dirname(root) or nil
  if vim.fs.find(prettier_configs, { upward = true, path = dir, stop = stop, limit = 1 })[1] then
    return true
  end
  local package_json = vim.fs.find("package.json", { upward = true, path = dir, stop = stop, limit = 1 })[1]
  if not package_json then
    return false
  end
  local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(package_json), "\n"))
  if not ok then
    -- package.json inválido não decide nada: avisa e segue no estilo PyCharm.
    vim.notify("jetbrains_format: package.json inválido em " .. package_json, vim.log.levels.WARN)
    return false
  end
  return type(decoded) == "table" and decoded.prettier ~= nil
end

--- Se o buffer deve ser formatado no estilo PyCharm.
function M.applies(bufnr)
  bufnr = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
  local path = vim.api.nvim_buf_get_name(bufnr)
  if path == "" or not filetype_set[vim.bo[bufnr].filetype] or not M.command() then
    return false
  end
  -- Markdown nos `ignores` do repo não é formatado (config/markdownlint.lua); sem este corte, o save e o
  -- <leader>cf chamariam o conform sem formatter e acusariam falha.
  if vim.bo[bufnr].filetype == "markdown" and require("config.markdownlint").ignored(path) then
    return false
  end
  return not has_prettier_config(path)
end

--- idea.properties com config/cache/log próprios: com o PyCharm aberto, o CLI recusa rodar
--- ("Only one instance of PyCharm can be run at a time") se usar os diretórios do IDE.
function M.properties_file()
  local base = vim.fn.stdpath("cache") .. "/jetbrains-format"
  local file = base .. "/idea.properties"
  if vim.fn.filereadable(file) == 0 then
    vim.fn.mkdir(base, "p")
    vim.fn.writefile({
      "idea.config.path=" .. base .. "/config",
      "idea.system.path=" .. base .. "/system",
      "idea.log.path=" .. base .. "/log",
    }, file)
  end
  return file
end

--- Definição do formatter para o conform (arquivo temporário: o CLI não lê stdin).
function M.formatter()
  return {
    command = function()
      return M.command() or "pycharm"
    end,
    args = { "format", "-allowDefaults", "$FILENAME" },
    stdin = false,
    env = function()
      return { PYCHARM_PROPERTIES = M.properties_file() }
    end,
  }
end

--- Formata o buffer de forma assíncrona. Com `write = true` (vindo do save), regrava se houve mudança.
--- Um pedido feito enquanto outro roda fica pendente e é refeito ao final.
function M.format(bufnr, opts)
  bufnr = bufnr == 0 and vim.api.nvim_get_current_buf() or bufnr
  opts = opts or {}
  local state = vim.b[bufnr]
  if state.jetbrains_format_running then
    state.jetbrains_format_pending = true
    return
  end
  state.jetbrains_format_running = true
  -- Sem lista fixa: o formatters_by_ft resolve "jetbrains" e os extras do filetype (no markdown, o lint --fix).
  require("conform").format({ bufnr = bufnr, async = true }, function(err, did_edit)
    if not vim.api.nvim_buf_is_valid(bufnr) then
      return
    end
    vim.b[bufnr].jetbrains_format_running = false
    if err then
      vim.notify("Formatação estilo PyCharm falhou: " .. err, vim.log.levels.ERROR)
    elseif did_edit and opts.write then
      vim.b[bufnr].jetbrains_format_writing = true
      vim.api.nvim_buf_call(bufnr, function()
        vim.cmd("silent update")
      end)
      vim.b[bufnr].jetbrains_format_writing = false
    end
    if vim.b[bufnr].jetbrains_format_pending then
      vim.b[bufnr].jetbrains_format_pending = false
      M.format(bufnr, opts)
    end
  end)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("jetbrains_format", { clear = true })
  -- Tira estes buffers do format-on-save síncrono do LazyVim (timeout de 3 s < ~8 s da JVM).
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = M.filetypes,
    callback = function(args)
      if M.applies(args.buf) then
        vim.b[args.buf].autoformat = false
        -- .vue só pelo `<leader>cf`: no template ({{ }}) o CLI diverge do IDE (~130 linhas no App.vue do
        -- lista-compra, mesmo com node_modules e sem wrap de interpolação) e o save desfaria o PyCharm.
        vim.b[args.buf].jetbrains_format = vim.bo[args.buf].filetype ~= "vue"
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    callback = function(args)
      local state = vim.b[args.buf]
      if state.jetbrains_format and not state.jetbrains_format_writing and vim.g.autoformat ~= false then
        M.format(args.buf, { write = true })
      end
    end,
  })
end

return M
