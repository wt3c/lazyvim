-- ~/.config/nvim/lua/config/markdownlint.lua
-- Qual config do markdownlint-cli2 vale para um arquivo, usada pelo lint (plugins/markdown-tools.lua) e pelo
-- --fix no format (plugins/formatting.lua):
--   * o `.markdownlint-cli2.jsonc` do repositório (procurado do arquivo até a raiz .git) vence o global;
--   * os `ignores` desse config tiram o arquivo do format e do lint do nvim — é como um repo protege arquivos
--     que não podem mudar (ex.: o brain dump imutável do seshat);
--   * o processo roda com cwd na pasta do config (ou do arquivo): o markdownlint-cli2 também lê o config do cwd,
--     então o resultado não pode depender da pasta em que o nvim foi aberto.

local M = {}

M.global = vim.fn.expand("~/.config/nvim/.markdownlint-cli2.jsonc")

local function absolute(path)
  return vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
end

--- Config do repositório do arquivo, ou nil.
function M.project_config(path)
  path = absolute(path)
  local root = vim.fs.root(path, ".git")
  local stop = root and vim.fs.dirname(root) or nil
  return vim.fs.find(".markdownlint-cli2.jsonc", { upward = true, path = vim.fs.dirname(path), stop = stop })[1]
end

--- Config a passar no --config.
function M.config(path)
  return M.project_config(path) or M.global
end

--- cwd do processo: pasta do config do repositório ou, sem ele, pasta do arquivo.
function M.cwd(path)
  local project = M.project_config(path)
  return vim.fs.dirname(project or absolute(path))
end

local function read_ignores(config)
  local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(config), "\n"), { skip_comments = true })
  if not ok then
    -- Config inválido não decide nada: avisa e segue sem ignorar (o markdownlint-cli2 vai acusar o erro).
    vim.notify("markdownlint: config inválido em " .. config .. ": " .. decoded, vim.log.levels.WARN)
    return {}
  end
  return type(decoded) == "table" and type(decoded.ignores) == "table" and decoded.ignores or {}
end

--- Se o arquivo casa com algum `ignores` do config do repositório (globs relativos à pasta do config).
function M.ignored(path)
  if path == "" then
    return false
  end
  local config = M.project_config(path)
  if not config then
    return false
  end
  local relative = vim.fs.relpath(vim.fs.dirname(config), absolute(path))
  if not relative then
    return false
  end
  for _, glob in ipairs(read_ignores(config)) do
    if vim.glob.to_lpeg(glob):match(relative) then
      return true
    end
  end
  return false
end

return M
