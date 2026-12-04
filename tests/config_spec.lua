-- Specs de invariantes da config (rodam com plenary/busted, sem instalar plugins).
-- Carregam os módulos de spec dos plugins e/ou leem o fonte para validar contratos.

local function read(path)
  return table.concat(vim.fn.readfile(path), "\n")
end

-- Encontra a spec de um plugin pelo nome ("autor/repo") numa lista de specs.
local function find_plugin(specs, name)
  for _, spec in ipairs(specs) do
    if type(spec) == "table" and spec[1] == name then
      return spec
    end
  end
  return nil
end

-- Conjunto de lhs (lado esquerdo) dos keymaps declarados numa spec.
local function lhs_set(spec)
  local set = {}
  for _, key in ipairs((spec and spec.keys) or {}) do
    local lhs = type(key) == "table" and key[1] or key
    set[lhs] = true
  end
  return set
end

describe("config/options", function()
  local src = read("lua/config/options.lua")

  it("padroniza o Telescope como picker", function()
    assert.truthy(src:find('lazyvim_picker%s*=%s*"telescope"'))
  end)

  it("não usa a forma deprecada do diagnostic float source", function()
    assert.is_nil(src:find('source%s*=%s*"always"'))
    assert.truthy(src:find("source%s*=%s*true"))
  end)

  it("mantém mecanismos de recuperação de escrita e crash", function()
    assert.is_nil(src:find("opt%.writebackup%s*=%s*false"))
    assert.is_nil(src:find("opt%.swapfile%s*=%s*false"))
  end)

  it("não força indentação de 4 espaços em todos os filetypes", function()
    assert.is_nil(src:find("opt%.shiftwidth%s*=%s*4"))
    assert.is_nil(src:find("opt%.tabstop%s*=%s*4"))
    local autocmds = read("lua/config/autocmds.lua")
    assert.truthy(autocmds:find('pattern = { "python", "htmldjango" }', 1, true))
    assert.truthy(autocmds:find("vim.opt_local.shiftwidth = 4", 1, true))
  end)
end)

describe("config/autocmds", function()
  it("agenda a verificação do dicionário ao carregar a configuração", function()
    local schedule = vim.schedule
    local callbacks = {}
    vim.schedule = function(callback)
      callbacks[#callbacks + 1] = callback
    end
    local ok, err = pcall(dofile, "lua/config/autocmds.lua")
    vim.schedule = schedule
    local timer = _G.__nvim_config_checktime_timer
    if timer and not timer:is_closing() then
      timer:stop()
      timer:close()
    end
    _G.__nvim_config_checktime_timer = nil
    assert.is_true(ok, tostring(err))
    assert.equals(1, #callbacks, "VeryLazy ocorre após VimEnter; a verificação não pode depender desse evento")
  end)

  it("recarregar autocmds.lua não acumula timers de checktime", function()
    local schedule = vim.schedule
    vim.schedule = function() end
    dofile("lua/config/autocmds.lua")
    local first = _G.__nvim_config_checktime_timer
    dofile("lua/config/autocmds.lua")
    local second = _G.__nvim_config_checktime_timer
    vim.schedule = schedule

    assert.is_not_nil(first)
    assert.are_not.equal(first, second)
    assert.is_true(first:is_closing())
    assert.is_false(second:is_closing())
    second:stop()
    second:close()
    _G.__nvim_config_checktime_timer = nil
  end)
end)

describe("instalação e remoção", function()
  it("a remoção não altera pacotes Python externos ao Neovim", function()
    assert.is_nil(read("uninstall.sh"):find("pip3 uninstall", 1, true))
  end)
end)

describe("config/python (resolvedor por buffer)", function()
  local python = require("config.python")

  local function project()
    local root = vim.fn.tempname()
    local bin = root .. "/.venv/bin"
    vim.fn.mkdir(bin, "p")
    vim.fn.mkdir(root .. "/app/views", "p")
    vim.fn.writefile({}, root .. "/pyproject.toml")
    for _, name in ipairs({ "python", "ruff" }) do
      vim.fn.writefile({ "#!/bin/sh" }, bin .. "/" .. name)
      vim.fn.setfperm(bin .. "/" .. name, "rwxr-xr-x")
    end
    return root
  end

  it("resolve raiz e venv a partir do arquivo do buffer, não do cwd", function()
    local root = project()
    local previous_venv = vim.env.VIRTUAL_ENV
    vim.env.VIRTUAL_ENV = nil
    vim.cmd.edit(vim.fn.fnameescape(root .. "/app/views/home.py"))
    local buf = vim.api.nvim_get_current_buf()

    assert.equal(root, python.root(buf))
    assert.equal(root .. "/.venv/bin/python", python.python(buf))
    assert.equal(root .. "/.venv/bin/ruff", python.executable("ruff", buf))

    vim.cmd("bwipeout!")
    vim.env.VIRTUAL_ENV = previous_venv
    vim.fn.delete(root, "rf")
  end)

  it("VIRTUAL_ENV ativo tem prioridade sobre o venv do projeto", function()
    local root = project()
    local active = project()
    local previous_venv = vim.env.VIRTUAL_ENV
    vim.env.VIRTUAL_ENV = active .. "/.venv"
    vim.cmd.edit(vim.fn.fnameescape(root .. "/app/views/home.py"))

    assert.equal(active .. "/.venv/bin/python", python.python(vim.api.nvim_get_current_buf()))

    vim.cmd("bwipeout!")
    vim.env.VIRTUAL_ENV = previous_venv
    vim.fn.delete(root, "rf")
    vim.fn.delete(active, "rf")
  end)
end)

describe("config/python (venv dedicado do Jupyter)", function()
  local python = require("config.python")
  local venv = vim.fn.stdpath("data") .. "/venvs/jupyter"

  it("usa Scripts/*.exe no Windows e bin/ no Unix", function()
    if vim.fn.has("win32") == 1 then
      assert.equal(venv .. "/Scripts", python.jupyter_bin())
      assert.equal(venv .. "/Scripts/python.exe", python.jupyter_executable("python"))
    else
      assert.equal(venv .. "/bin", python.jupyter_bin())
      assert.equal(venv .. "/bin/python", python.jupyter_executable("python"))
    end
  end)

  it("options, jupyter-tools e health não fixam o layout Unix do venv", function()
    for _, file in ipairs({ "lua/config/options.lua", "lua/plugins/jupyter-tools.lua", "lua/nvim_config/health.lua" }) do
      assert.is_nil(read(file):find("venvs/jupyter/bin", 1, true), file)
    end
  end)
end)

describe("config/docker (Compose)", function()
  local docker = require("config.docker")

  it("prefere docker compose v2 e roda no diretório do compose file", function()
    local root = vim.fn.tempname()
    vim.fn.mkdir(root .. "/services/api", "p")
    vim.fn.writefile({ "services: {}" }, root .. "/compose.yaml")
    vim.cmd.edit(vim.fn.fnameescape(root .. "/services/api/main.py"))

    local exepath, system = vim.fn.exepath, vim.system
    vim.fn.exepath = function(name)
      return ({ docker = "/usr/bin/docker", ["docker-compose"] = "/usr/bin/docker-compose" })[name] or ""
    end
    vim.system = function()
      return {
        wait = function()
          return { code = 0 }
        end,
      }
    end
    docker.reset()
    local command, cwd = docker.compose({ "up", "-d" }, vim.api.nvim_get_current_buf())
    vim.fn.exepath, vim.system = exepath, system
    docker.reset()

    assert.same({ "/usr/bin/docker", "compose", "up", "-d" }, command)
    assert.equal(root, cwd)
    vim.cmd("bwipeout!")
    vim.fn.delete(root, "rf")
  end)
end)

describe("config/keymaps", function()
  local src = read("lua/config/keymaps.lua")

  it("usa vim.diagnostic.jump (não goto_prev/goto_next)", function()
    assert.is_nil(src:find("diagnostic%.goto_prev"))
    assert.is_nil(src:find("diagnostic%.goto_next"))
    assert.truthy(src:find("diagnostic%.jump"))
    assert.is_nil(src:find("float%s*=%s*true"))
    assert.truthy(src:find("on_jump%s*="))
  end)

  it("mantém os atalhos de comentário sem depender do mini.comment", function()
    for _, lhs in ipairs({ "<C-_>", "<C-/>", "<A-/>", "<leader>/" }) do
      assert.truthy(src:find('"' .. lhs .. '", "gcc", { remap = true', 1, true))
      assert.truthy(src:find('"' .. lhs .. '", "gc", { remap = true', 1, true))
    end
    assert.truthy(src:find('"<C-_>", "<Esc>gcca", { remap = true', 1, true))
  end)

  it("renomeia via Snacks.rename e envia exclusões para a lixeira quando possível", function()
    assert.truthy(src:find("Snacks.rename.rename_file()", 1, true))
    assert.is_nil(src:find('cmd = "saveas"', 1, true))
    assert.truthy(src:find('{ "gio", "trash"', 1, true))
  end)

  it("não regride os keymaps de LSP do LazyVim", function()
    assert.is_nil(src:find("lsp%.buf%.definition"))
    assert.is_nil(src:find("lsp%.buf%.references"))
  end)

  it("oferece dicionários de português e inglês", function()
    assert.truthy(src:find('host = language == "pt" and "pt.wiktionary.org" or "en.wiktionary.org"', 1, true))
    assert.truthy(src:find('"<leader>zp"', 1, true))
    assert.truthy(src:find('"<leader>ze"', 1, true))
    assert.truthy(src:find('"<leader>zd"', 1, true))
  end)

  it("duplica <leader>cf (formatação do LazyVim) em Ctrl+Alt+L e Ctrl+Alt+/", function()
    assert.truthy(src:find('for _, lhs in ipairs({ "<C-M-l>", "<C-M-/>", "<C-M-_>" }) do', 1, true))
    assert.truthy(src:find('vim.keymap.set({ "n", "i", "x", "s" }, lhs, format, { desc = "Format" })', 1, true))
    assert.truthy(src:find('vim.keymap.set({ "n", "x" }, "<leader>cf", format, { desc = "Format" })', 1, true))
  end)

  it("no estilo PyCharm, o atalho de formatar roda assíncrono (o formatter leva segundos)", function()
    assert.truthy(src:find("if jetbrains_format.applies(0) then\n    jetbrains_format.format(0)", 1, true))
    assert.truthy(src:find("LazyVim.format({ force = true })", 1, true))
  end)

  it("alterna entre as abas (buffers) com Alt+setas", function()
    assert.truthy(src:find('"<A-Left>", "<cmd>bprevious<cr>"', 1, true))
    assert.truthy(src:find('"<A-Right>", "<cmd>bnext<cr>"', 1, true))
  end)
end)

describe("compatibilidade com Neovim 0.12", function()
  it("não usa aliases Lua e opções de keymap depreciados", function()
    for _, file in ipairs({ "lua/config/lazy.lua", "lua/plugins/git-modern.lua", "lua/plugins/python-tools.lua" }) do
      local content = read(file)
      assert.is_nil(content:find("vim%.loop"))
      assert.is_nil(content:find("buffer%s*="))
    end
  end)

  it("não repete o override depreciado de stylize_markdown", function()
    assert.is_nil(read("lua/plugins/modern-ui.lua"):find('["vim.lsp.util.stylize_markdown"]', 1, true))
  end)

  it("usa vim.system no bootstrap de processo comum", function()
    local content = read("lua/config/lazy.lua")
    assert.is_truthy(content:find('%.system%({ "git", "clone"'))
    assert.is_nil(content:find("vim.fn.system", 1, true))
  end)

  it("oferece checkhealth próprio", function()
    assert.is_function(require("nvim_config.health").check)
  end)

  it("checkhealth reconhece python e win32yank no Windows", function()
    local available = { python = true, win32yank = true }
    local saved = {
      has = vim.fn.has,
      executable = vim.fn.executable,
      exepath = vim.fn.exepath,
      host = vim.g.python3_host_prog,
      health = vim.health,
    }
    local messages = {}
    local function record(level)
      return function(msg)
        table.insert(messages, level .. ": " .. msg)
      end
    end
    vim.fn.has = function(feature)
      return feature == "win32" and 1 or saved.has(feature)
    end
    vim.fn.executable = function(name)
      return available[name] and 1 or 0
    end
    vim.fn.exepath = function(name)
      return available[name] and name or ""
    end
    vim.g.python3_host_prog = nil
    vim.health = { start = function() end, ok = record("ok"), warn = record("warn"), error = record("error") }

    local ok, err = pcall(require("nvim_config.health").check)

    vim.fn.has, vim.fn.executable, vim.fn.exepath = saved.has, saved.executable, saved.exepath
    vim.g.python3_host_prog = saved.host
    vim.health = saved.health
    assert(ok, err)
    local output = table.concat(messages, "\n")
    assert.is_truthy(output:find("ok: python encontrado", 1, true), output)
    assert.is_nil(output:find("python3 não encontrado", 1, true), output)
    assert.is_truthy(output:find("ok: Clipboard Windows disponível (win32yank)", 1, true), output)
  end)

  it("verifica dependências essenciais do venv-selector e do Mason", function()
    local health = read("lua/nvim_config/health.lua")
    local install = read("install.sh")
    for _, tool in ipairs({ "fd", "unzip", "tar", "gzip" }) do
      assert.is_truthy(health:find('{ "' .. tool .. '"', 1, true))
    end
    assert.is_truthy(
      install:find("required_tools=(git curl rg fd make cc tree-sitter node npm python3 uv unzip tar gzip)", 1, true)
    )
    assert.is_truthy(install:find("pynvim jupyter-client jupytext ipykernel", 1, true))
    assert.is_truthy(health:find('{ "pynvim", "jupyter_client", "jupytext", "ipykernel" }', 1, true))
    assert.is_truthy(read("quick-install.sh"):find('exec "$NVIM_DIR/install.sh" "$@"', 1, true))
  end)

  it("usa a implementação atual do jupytext com executável isolado", function()
    local content = read("lua/plugins/jupyter-tools.lua")
    assert.is_truthy(content:find('"goerz/jupytext.nvim"', 1, true))
    assert.is_truthy(content:find('python.jupyter_executable("jupytext")', 1, true))
    assert.is_nil(content:find('"GCBallesteros/jupytext.nvim"', 1, true))
  end)

  it("renderiza imagens via ImageMagick sem gerenciador LuaRocks", function()
    local content = read("lua/plugins/jupyter-tools.lua")
    assert.is_truthy(content:find('processor = "magick_cli"', 1, true))
    assert.is_nil(content:find("vhyrro/luarocks.nvim", 1, true))
    assert.is_truthy(read("lua/config/lazy.lua"):find("rocks = { enabled = false }", 1, true))
  end)

  it("image.nvim só carrega como dependência do Molten", function()
    local image = find_plugin(require("plugins.jupyter-tools"), "3rd/image.nvim")
    assert.is_true(image.lazy)
  end)

  it("lazy.nvim não verifica atualizações em segundo plano", function()
    assert.truthy(read("lua/config/lazy.lua"):find("checker = { enabled = false }", 1, true))
  end)
end)

describe("correcoes de robustez", function()
  it("markdownlint não exige configuração global inexistente", function()
    local content = read("lua/plugins/markdown-tools.lua")
    assert.is_nil(content:find("~/.markdownlint.json", 1, true))
  end)

  it("docker exec usa argv e não concatena entrada do usuário", function()
    local content = read("lua/config/keymaps.lua")
    assert.is_truthy(content:find('{ docker, "exec", "-it", container, "/bin/bash" }', 1, true))
    assert.is_nil(content:find('"terminal docker exec -it " .. container', 1, true))
  end)

  it("Python, Django e Docker não são interpolados em comandos de shell", function()
    local content = read("lua/config/keymaps.lua")
    assert.is_nil(content:find("<cmd>!", 1, true))
    assert.is_nil(content:find("<cmd>terminal", 1, true))
    assert.is_truthy(content:find("vim.fn.jobstart(command, { term = true", 1, true))
  end)

  it("download assíncrono comum usa vim.system, não jobstart", function()
    local content = read("lua/config/autocmds.lua")
    assert.is_truthy(content:find("pcall(vim.system", 1, true))
    assert.is_nil(content:find("vim.fn.jobstart", 1, true))
  end)

  it("docker system prune pede confirmação", function()
    local content = read("lua/config/keymaps.lua")
    assert.is_truthy(content:find('vim.ui.select({ "Cancelar", "Executar docker system prune" }', 1, true))
  end)

  it("não anexa Gitsigns a notebooks interceptados pelo Jupytext", function()
    local content = read("lua/plugins/git-modern.lua")
    assert.is_truthy(content:find('match("%.ipynb$")', 1, true))
    assert.is_truthy(content:find("return false", 1, true))
  end)

  it("hot reload de tema compara syntax_on com 1 e não dispara eventos artificiais", function()
    local content = read("lua/plugins/omarchy-theme-hotreload.lua")
    assert.truthy(content:find('vim.fn.exists("syntax_on") == 1', 1, true))
    assert.is_nil(content:find('nvim_exec_autocmds("VimEnter"', 1, true))
    assert.is_nil(content:find('nvim_exec_autocmds("ColorScheme"', 1, true))
  end)

  it("auto-instalação de LSP usa a API pública e não reinstala pacote em andamento", function()
    local content = read("lua/config/lsp_autoinstall.lua")
    assert.is_nil(content:find("mason-lspconfig.mappings", 1, true))
    assert.truthy(content:find("get_available_servers", 1, true))
    assert.truthy(content:find("is_installing()", 1, true))
  end)

  it("exemplo de conexão SQL não traz credencial", function()
    local content = read("lua/plugins/sql-tools.lua")
    assert.is_nil(content:find("user:password", 1, true))
    assert.truthy(content:find("vim.env.DATABASE_URL", 1, true))
  end)

  it("fallbacks de Python não tratam string vazia como executável", function()
    for _, file in ipairs({ "lua/plugins/python-tools.lua", "lua/config/python.lua" }) do
      local content = read(file)
      assert.is_truthy(content:find('if path ~= "" then', 1, true))
      assert.is_nil(content:find('exepath("python3") or vim.fn.exepath', 1, true))
    end
  end)
end)

describe("plugins/formatting (conform)", function()
  local conform = find_plugin(require("plugins.formatting"), "stevearc/conform.nvim")

  it("Python usa Ruff: format + organize imports", function()
    assert.is_not_nil(conform)
    assert.same({ "ruff_format", "ruff_organize_imports" }, conform.opts.formatters_by_ft.python)
  end)

  it("Rust usa rustfmt da toolchain ativa", function()
    assert.same({ "rustfmt" }, conform.opts.formatters_by_ft.rust)
  end)

  it("o formatter jetbrains chama o `format` do PyCharm num arquivo temporário, com config isolada", function()
    local jetbrains = conform.opts.formatters.jetbrains
    assert.is_false(jetbrains.stdin)
    assert.same({ "format", "-allowDefaults", "$FILENAME" }, jetbrains.args)
    assert.truthy(jetbrains.env().PYCHARM_PROPERTIES:match("idea%.properties$"))
  end)

  it("markdownlint_fix corrige o markdown de verdade com o config global", function()
    local fix = conform.opts.formatters.markdownlint_fix
    local mason = vim.fn.stdpath("data") .. "/mason/bin/markdownlint-cli2"
    local exe = vim.fn.executable(fix.command) == 1 and fix.command or mason
    if vim.fn.executable(exe) == 0 then
      pending("[SKIP] markdownlint-cli2 não instalado")
      return
    end
    assert.is_false(fix.stdin)
    -- Nome com ponto, como o arquivo temporário do conform (.conform.<n>.<arquivo>).
    local file = vim.fn.tempname() .. "/.conform.1.a.md"
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":h"), "p")
    vim.fn.writefile({ "# T", "", "", "texto", "## x", "linha" }, file)
    -- args e cwd são funções (self, ctx), como o conform as chama: o config depende do repositório do arquivo.
    local ctx = { filename = file }
    local args = vim.tbl_map(function(arg)
      return arg == "$FILENAME" and file or arg
    end, fix.args(fix, ctx))
    local result = vim.system(vim.list_extend({ exe }, args), { cwd = fix.cwd(fix, ctx) }):wait()
    assert.truthy(vim.tbl_contains(fix.exit_codes, result.code), result.stderr)
    assert.same({ "# T", "", "texto", "", "## x", "", "linha" }, vim.fn.readfile(file))
    vim.fn.delete(vim.fn.fnamemodify(file, ":h"), "rf")
  end)
end)

describe("config/jetbrains_format (estilo PyCharm)", function()
  local jb = require("config.jetbrains_format")
  local by_ft = find_plugin(require("plugins.formatting"), "stevearc/conform.nvim").opts.formatters_by_ft
  local dir

  local function buffer(relative, filetype)
    local path = dir .. "/" .. relative
    vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
    vim.fn.writefile({ "" }, path)
    local bufnr = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_buf_set_name(bufnr, path)
    vim.bo[bufnr].filetype = filetype
    return bufnr
  end

  before_each(function()
    dir = vim.fn.resolve(vim.fn.tempname())
    vim.fn.mkdir(dir .. "/.git", "p") -- raiz do projeto: a busca por config não sobe além dela
    vim.g.jetbrains_formatter = "true" -- executável presente em qualquer máquina
  end)

  after_each(function()
    vim.g.jetbrains_formatter = nil
    vim.fn.delete(dir, "rf")
  end)

  it("vale para web e markdown num projeto sem config de Prettier", function()
    for ft, file in pairs({ typescript = "a.ts", vue = "src/A.vue", markdown = "docs/a.md", yaml = "ci.yml" }) do
      assert.is_true(jb.applies(buffer(file, ft)), ft)
    end
  end)

  it("não vale para Python nem Lua", function()
    assert.is_false(jb.applies(buffer("a.py", "python")))
    assert.is_false(jb.applies(buffer("a.lua", "lua")))
  end)

  it("respeita o Prettier do time quando o repo tem .prettierrc", function()
    vim.fn.writefile({ "{}" }, dir .. "/.prettierrc")
    assert.is_false(jb.applies(buffer("src/a.ts", "typescript")))
  end)

  it("respeita a chave prettier do package.json, mas não a dependência", function()
    vim.fn.writefile({ '{"devDependencies": {"prettier": "^3.0.0"}}' }, dir .. "/package.json")
    assert.is_true(jb.applies(buffer("src/a.ts", "typescript")))
    vim.fn.writefile({ '{"prettier": {"semi": false}}' }, dir .. "/package.json")
    assert.is_false(jb.applies(buffer("src/b.ts", "typescript")))
  end)

  it("cai no Prettier quando o PyCharm não está instalado", function()
    vim.g.jetbrains_formatter = "/nao/existe/pycharm"
    assert.is_false(jb.applies(buffer("a.ts", "typescript")))
  end)

  it("o conform escolhe jetbrains ou o Prettier conforme o projeto", function()
    assert.same({ "jetbrains" }, by_ft.typescript(buffer("a.ts", "typescript")))
    assert.same({ "jetbrains" }, by_ft.vue(buffer("A.vue", "vue")))
    assert.same({ "jetbrains", "markdownlint_fix" }, by_ft.markdown(buffer("a.md", "markdown")))
    vim.fn.writefile({ "{}" }, dir .. "/.prettierrc")
    assert.same({ "prettier" }, by_ft.typescript(buffer("b.ts", "typescript")))
    assert.same({ "prettier", "md_table_sep", "markdownlint_fix" }, by_ft.markdown(buffer("b.md", "markdown")))
  end)

  it("a formatação em segundo plano usa os formatters do filetype (markdown inclui o lint --fix)", function()
    local captured
    local original = package.loaded.conform
    package.loaded.conform = {
      format = function(opts)
        captured = opts
      end,
    }
    local ok, err = pcall(jb.format, buffer("a.md", "markdown"))
    package.loaded.conform = original
    assert(ok, err)
    assert.is_nil(captured.formatters) -- sem lista fixa: o conform resolve formatters_by_ft
    assert.is_true(captured.async)
  end)

  it("o save formata em segundo plano, exceto .vue (o CLI diverge do IDE no template)", function()
    jb.setup()
    local ts = buffer("a.ts", "typescript")
    local vue = buffer("A.vue", "vue")
    assert.is_true(vim.b[ts].jetbrains_format)
    assert.is_false(vim.b[ts].autoformat)
    assert.is_falsy(vim.b[vue].jetbrains_format)
    assert.is_false(vim.b[vue].autoformat) -- nem o save síncrono do LazyVim reformata o .vue
  end)

  it("gera o idea.properties com config, cache e log isolados do PyCharm aberto", function()
    local content = table.concat(vim.fn.readfile(jb.properties_file()), "\n")
    for _, key in ipairs({ "idea.config.path=", "idea.system.path=", "idea.log.path=" }) do
      assert.truthy(content:find(key, 1, true), key)
    end
  end)
end)

describe("plugins/python-tools", function()
  local specs = require("plugins.python-tools")
  local lsp = find_plugin(specs, "neovim/nvim-lspconfig")

  it("Ruff LSP não formata (conform é o dono da formatação)", function()
    assert.is_false(lsp.opts.servers.ruff.init_options.settings.format.enable)
  end)

  it("Mason e Treesitter só declaram o que o extra lang.python não traz", function()
    local mason = { ensure_installed = {} }
    find_plugin(specs, "mason-org/mason.nvim").opts(nil, mason)
    assert.same({ "mypy", "debugpy" }, mason.ensure_installed)

    local treesitter = { ensure_installed = {} }
    find_plugin(specs, "nvim-treesitter/nvim-treesitter").opts(nil, treesitter)
    assert.same({ "htmldjango", "css" }, treesitter.ensure_installed)
  end)

  it("delega o DAP base ao extra oficial e mantém apenas a extensão Python", function()
    local lazyvim = read("lazyvim.json")
    local dap_python = find_plugin(specs, "mfussenegger/nvim-dap-python")
    local keys = lhs_set(dap_python)

    assert.truthy(lazyvim:find('"lazyvim.plugins.extras.dap.core"', 1, true))
    assert.is_not_nil(dap_python)
    assert.is_nil(find_plugin(specs, "mfussenegger/nvim-dap"))
    assert.is_true(keys["<leader>dPr"])
    assert.is_nil(keys["<leader>dj"])
    assert.is_nil(keys["<leader>dl"])
  end)
end)

describe("plugins/completion (blink.cmp)", function()
  local blink = find_plugin(require("plugins.completion"), "saghen/blink.cmp")

  it("habilita ghost text e signature help", function()
    assert.is_not_nil(blink)
    assert.is_true(blink.opts.completion.ghost_text.enabled)
    assert.is_true(blink.opts.signature.enabled)
  end)
end)

describe("plugins/editor-extras", function()
  local specs = require("plugins.editor-extras")

  it("inclui Harpoon e Oil; substituição no projeto fica com o grug-far do LazyVim", function()
    assert.is_nil(find_plugin(specs, "nvim-pack/nvim-spectre"))
    assert.is_not_nil(find_plugin(specs, "ThePrimeagen/harpoon"))
    assert.is_not_nil(find_plugin(specs, "stevearc/oil.nvim"))
  end)
end)

describe("plugins redundantes com o LazyVim/Snacks", function()
  it("não declara ferramentas já trazidas pelos extras", function()
    assert.same(
      { "yaml-language-server", "bash-language-server", "shellcheck", "prettier" },
      find_plugin(require("plugins.mason-tools"), "mason-org/mason.nvim").opts.ensure_installed
    )
    assert.equal(0, vim.fn.filereadable("lua/plugins/docker-tools.lua"))
    assert.equal(0, vim.fn.filereadable("lua/plugins/colorschemes.lua"))
    assert.equal(0, vim.fn.filereadable("lua/plugins/comments.lua"))
    assert.is_nil(read("lazyvim.json"):find("typescript.vtsls", 1, true))
  end)

  it("deixa a instalação dos adaptadores de debug só com a lista do Mason", function()
    local dap = find_plugin(require("plugins.mason-tools"), "jay-babu/mason-nvim-dap.nvim")
    assert.is_not_nil(dap)
    assert.is_true(dap.optional)
    assert.is_false(dap.opts.automatic_installation)
  end)
end)

describe("plugins/modern-ui", function()
  local specs = require("plugins.modern-ui")

  it("inclui o treesitter-context", function()
    assert.is_not_nil(find_plugin(specs, "nvim-treesitter/nvim-treesitter-context"))
  end)

  it("não inclui mini.indentscope (duplicava o snacks.indent)", function()
    assert.is_nil(find_plugin(specs, "nvim-mini/mini.indentscope"))
  end)

  it("indent guides em cores discretas e scope com a cor cheia do nível", function()
    local indent = find_plugin(specs, "folke/snacks.nvim").opts.indent
    local dim, full = {}, {}
    for i = 1, 8 do
      dim[i] = "IndentGuideDim" .. i
      full[i] = "SnacksIndent" .. i
    end
    assert.same(dim, indent.indent.hl)
    assert.same(full, indent.scope.hl)
  end)

  it("anima o scope devagar, do cursor para fora", function()
    local animate = find_plugin(specs, "folke/snacks.nvim").opts.indent.animate
    assert.equals("out", animate.style)
    assert.same({ step = 40, total = 800 }, animate.duration)
  end)

  it("autocmds.lua ativa as cores discretas das indent guides", function()
    assert.truthy(read("lua/config/autocmds.lua"):find('require("config.indent_colors").setup()', 1, true))
  end)

  it("which-key usa o spec padrão do LazyVim, sem override local", function()
    assert.is_nil(find_plugin(specs, "folke/which-key.nvim"))
  end)

  it("usa Snacks para notificações e referências, sem notify/illuminate/dressing locais", function()
    for _, name in ipairs({ "rcarriga/nvim-notify", "RRethy/vim-illuminate", "stevearc/dressing.nvim" }) do
      assert.is_nil(find_plugin(specs, name))
    end
    assert.is_false(vim.tbl_contains(find_plugin(specs, "folke/noice.nvim").dependencies, "rcarriga/nvim-notify"))
  end)

  it("telescope é aditivo (sem config/dependências redundantes)", function()
    local telescope = find_plugin(specs, "nvim-telescope/telescope.nvim")
    assert.is_nil(telescope.config)
    assert.is_nil(telescope.dependencies)
  end)
end)

describe("plugins/test-runner (sem colisão terminal × teste)", function()
  local specs = require("plugins.test-runner")

  it("habilita o extra Rust do LazyVim", function()
    local config = vim.json.decode(read("lazyvim.json"))
    assert.is_true(vim.tbl_contains(config.extras, "lazyvim.plugins.extras.lang.rust"))
  end)

  it("preserva os adaptadores Python e Go ao incorporar Rust", function()
    local saved = {
      python = package.loaded["neotest-python"],
      golang = package.loaded["neotest-golang"],
      rust = package.loaded["rustaceanvim.neotest"],
    }
    package.loaded["neotest-python"] = function(opts)
      return opts
    end
    package.loaded["neotest-golang"] = function(opts)
      return { name = "neotest-golang", options = opts }
    end
    local rust = { name = "rustaceanvim" }
    package.loaded["rustaceanvim.neotest"] = rust
    local ok, opts = pcall(find_plugin(specs, "nvim-neotest/neotest").opts, nil, {
      adapters = { ["neotest-golang"] = { dap_go_enabled = true }, ["rustaceanvim.neotest"] = {} },
    })
    package.loaded["neotest-python"] = saved.python
    package.loaded["neotest-golang"] = saved.golang
    package.loaded["rustaceanvim.neotest"] = saved.rust
    assert.is_true(ok, tostring(opts))
    assert.equal(3, #opts.adapters)
    assert.equals("pytest", opts.adapters[1].runner)
    assert.equals("neotest-golang", opts.adapters[2].name)
    assert.same(rust, opts.adapters[3])
  end)

  it("não descobre testes nos artefatos de compilação do Cargo", function()
    local previous = package.loaded["neotest-python"]
    package.loaded["neotest-python"] = function(opts)
      return opts
    end
    local ok, opts = pcall(find_plugin(specs, "nvim-neotest/neotest").opts)
    package.loaded["neotest-python"] = previous
    assert.is_true(ok, tostring(opts))
    assert.is_false(opts.discovery.filter_dir("target"))
    assert.is_true(opts.discovery.filter_dir("src"))
  end)

  it("habilita o extra Go do LazyVim", function()
    local config = vim.json.decode(read("lazyvim.json"))
    assert.is_true(vim.tbl_contains(config.extras, "lazyvim.plugins.extras.lang.go"))
  end)

  it("preserva Python e instancia o adaptador Go fornecido pelo extra", function()
    local python = package.loaded["neotest-python"]
    local golang = package.loaded["neotest-golang"]
    package.loaded["neotest-python"] = function(opts)
      return opts
    end
    package.loaded["neotest-golang"] = function(opts)
      return { name = "neotest-golang", options = opts }
    end
    local ok, opts = pcall(find_plugin(specs, "nvim-neotest/neotest").opts, nil, {
      adapters = { ["neotest-golang"] = { dap_go_enabled = true } },
    })
    package.loaded["neotest-python"] = python
    package.loaded["neotest-golang"] = golang
    assert.is_true(ok, tostring(opts))
    assert.equals("pytest", opts.adapters[1].runner)
    assert.equals("neotest-golang", opts.adapters[2].name)
    assert.is_true(opts.adapters[2].options.dap_go_enabled)
  end)

  it("terminal usa Snacks.terminal com <leader>T*, não <leader>tf", function()
    assert.is_nil(find_plugin(specs, "akinsho/toggleterm.nvim"))
    local keys = lhs_set(find_plugin(specs, "folke/snacks.nvim"))
    assert.is_nil(keys["<leader>tf"])
    local terminal_keys =
      { "<C-\\>", "<leader>Tf", "<leader>Th", "<leader>Tv", "<leader>Tp", "<leader>Tl", "<leader>Tg" }
    for _, lhs in ipairs(terminal_keys) do
      assert.is_true(keys[lhs], lhs)
    end
  end)

  it("pytest não força xdist nem log DEBUG por padrão", function()
    local previous = package.loaded["neotest-python"]
    package.loaded["neotest-python"] = function(opts)
      return opts
    end
    local opts = find_plugin(specs, "nvim-neotest/neotest").opts()
    package.loaded["neotest-python"] = previous

    local args = table.concat(opts.adapters[1].args, " ")
    assert.is_nil(args:find("-n auto", 1, true))
    assert.is_nil(args:find("DEBUG", 1, true))
  end)

  it("neotest mantém <leader>tf (Test: Run File)", function()
    local keys = lhs_set(find_plugin(specs, "nvim-neotest/neotest"))
    assert.is_true(keys["<leader>tf"])
  end)

  it("neotest ignora ambientes e caches durante a descoberta", function()
    local previous = package.loaded["neotest-python"]
    package.loaded["neotest-python"] = function(opts)
      return opts
    end

    local opts = find_plugin(specs, "nvim-neotest/neotest").opts()
    package.loaded["neotest-python"] = previous

    for _, name in ipairs({ ".git", ".pytest_cache", ".venv", "__pycache__" }) do
      assert.is_false(opts.discovery.filter_dir(name))
    end
    assert.is_true(opts.discovery.filter_dir("tests"))
  end)
end)

describe("plugins/git-modern (gitsigns com API atual)", function()
  local src = read("lua/plugins/git-modern.lua")

  it("usa nav_hunk e não chama APIs removidas/deprecadas", function()
    assert.truthy(src:find("nav_hunk"))
    assert.is_nil(src:find("gs%.undo_stage_hunk"))
    assert.is_nil(src:find("gs%.next_hunk"))
    assert.is_nil(src:find("gs%.prev_hunk"))
  end)
end)

describe("plugins/quicknote", function()
  local quicknote = require("plugins.quicknote")

  -- `cmd` registra o comando no handler do lazy; ao carregar o plugin por
  -- qualquer outra via o handler roda nvim_del_user_command sobre o comando --
  -- e :Telescope pertence ao telescope.nvim, nao ao quicknote (que so registra
  -- uma extensao). Declarar `cmd = { "Telescope" }` aqui apagava o :Telescope
  -- real e matava todo <leader>f* sempre que o quicknote carregava antes.
  it("não sequestra o :Telescope como gatilho de lazy-load", function()
    for _, cmd in ipairs(quicknote.cmd or {}) do
      assert.are_not.equal("Telescope", cmd)
    end
  end)

  it("só carrega o plugin para exibir sinais em arquivos de projetos com .quicknote/", function()
    local content = read("lua/plugins/quicknote.lua")
    assert.truthy(content:find('vim.bo[ev.buf].buftype ~= ""', 1, true))
    assert.truthy(content:find('"/.quicknote"', 1, true))
  end)
end)

describe("plugins/themery", function()
  local themery = require("plugins.themery")

  it("carrega sob demanda sem reaplicar o tema no VimEnter", function()
    assert.is_not_false(themery.lazy)
    assert.is_nil(themery.init)
    assert.truthy(vim.tbl_contains(themery.cmd, "Themery"))
  end)
end)

describe("plugins/omarchy-themes", function()
  local specs = require("plugins.omarchy-themes")

  it("usa o monokai-pro upstream (gthelding/monokai-pro.nvim foi removido do GitHub)", function()
    assert.is_nil(find_plugin(specs, "gthelding/monokai-pro.nvim"))
    assert.is_true(find_plugin(specs, "loctvl842/monokai-pro.nvim").lazy)
  end)
end)

describe("plugins/herdr-nvim", function()
  it("usa prefixo próprio, sem disputar <leader>a com o claudecode.nvim", function()
    local spec = find_plugin({ dofile("lua/plugins/herdr-nvim.lua") }, "ChmaraX/herdr-nvim")
    assert.is_not_nil(spec)
    assert.are.equal("<leader>H", spec.opts.prefix)
  end)
end)

describe("workflow de CI", function()
  it("instala Ruff e Mypy de forma síncrona antes do smoke", function()
    local workflow = read(".github/workflows/test.yml")
    local install = workflow:find("uv tool install ruff && uv tool install mypy", 1, true)
    assert.is_not_nil(install)
    assert.is_true(install < workflow:find("make test-smoke", 1, true))
  end)
end)
