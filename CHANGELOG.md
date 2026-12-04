# 🚀 Changelog - Reconfiguração Completa do LazyVim

## Não lançado

### Abrir a pasta no gerenciador de arquivos

- `<leader>fo` abre a pasta do arquivo atual no gerenciador de arquivos padrão (`vim.ui.open` → `xdg-open`).

### Formatação no estilo do PyCharm

- Web (TS/JS/Vue/CSS/HTML/JSON/YAML) e markdown usam o formatador de linha de comando do PyCharm (`pycharm format`,
  esquema `Default`) em projetos sem config de Prettier. O resultado é idêntico ao Reformat Code do IDE, exceto a
  ordem dos imports (`<leader>co` organiza). Repos com `.prettierrc`, `prettier.config.*` ou chave `prettier` no
  `package.json` continuam com o Prettier.
- Como a JVM leva ~8 s, o save grava na hora e o arquivo é reformatado e regravado em segundo plano. Editar durante a
  formatação descarta o resultado. `<leader>cf`, `Ctrl+Alt+L` e `Ctrl+Alt+/` também formatam de forma assíncrona.
- `.vue` não formata no save, só pelo `<leader>cf`: no template (`{{ }}`) o CLI diverge do Reformat Code do IDE
  (~130 linhas no `App.vue` do lista-compra) e o save desfaria a formatação do PyCharm.
- O CLI roda com config e cache próprios (`~/.cache/nvim/jetbrains-format`), então funciona com o PyCharm aberto.

### Correção do CI

- Runner de testes executa só os specs desta configuração, sem os do plenary clonado em `tests/.deps`.
- Job `smoke` instala Ruff e Mypy com `uv tool` antes de iniciar, sem depender da instalação em segundo plano do Mason.
- Primeiro boot não dispara mais `Package is already installing`: os adaptadores de debug são instalados só pela lista
  do Mason.

### Rastro do cursor

- Adicionado rastro ao mover o cursor no modo normal, com cores do tema, em buffers de arquivo, inclusive linhas vazias.
- `<leader>uR` liga e desliga o rastro; arquivos grandes e buffers abertos em mais de uma janela não são animados.

### Documentação do README

- Adicionado sumário e corrigidas as orientações de instalação, recuperação de plugins, Ruff, Quicknote e Tutor.
- Atualizado o suporte Rust e a descrição dos testes; reduzida a repetição de atalhos e instruções.

### Revisão geral da configuração

- Fechamento de buffers usa Snacks e preserva os splits; fechar os demais mantém o buffer atual.
- Exclusão de arquivo fecha o buffer que originou a confirmação, mesmo após trocar de buffer.
- Alternância claro/escuro define o background antes do colorscheme e vale apenas na sessão.
- Verificação do dicionário português é agendada após carregar os autocmds, sem depender de VimEnter.
- Backups preservam `lazy-lock.json`, aceitam ausência de Ruff e respeitam `XDG_CONFIG_HOME`.
- Restauração aceita caminhos com espaços, salva Neovim/Ruff e aborta se o snapshot de segurança falhar.
- Diagnóstico do Ruff resolve venv/PATH/Mason, mostra a configuração efetiva e propaga falhas.
- Desinstalação deixa de oferecer a remoção de pacotes Python globais de outros ambientes.
- Runner isola cache/estado, soma todas as suítes e reprova saída não zero ou ausência de testes.
- Adicionados testes reais dos scripts e regressões do editor; `make test-go` e `make test-rust` integram
  os perfis opcionais ao runner com limite de tempo.

### Desenvolvimento Rust

- Habilitado o extra oficial Rust do LazyVim: rustaceanvim, crates.nvim, Treesitter e CodeLLDB.
- Formatação Rust com rustfmt via Conform; rust-analyzer usa Clippy para diagnósticos.
- Neotest incorpora o adaptador Rust junto de Python e Go e ignora o diretório de compilação `target`.
- Adicionado teste real com projeto Cargo temporário para LSP, formatação, Clippy, testes e depuração.

### Desenvolvimento Go

- Habilitado o extra Go do LazyVim: gopls, goimports/gofumpt, Treesitter e Delve.
- Neotest carrega o adaptador Go fornecido pelo extra junto do adaptador Python.
- Adicionado teste de integração com módulo Go real para LSP, formatação, testes e configuração do depurador.

### 🧹 Plugins redundantes com o LazyVim/Snacks

- Removidos **nvim-spectre** (substituído pelo grug-far do LazyVim em `<leader>sr`), **ToggleTerm** (terminais via
  `Snacks.terminal`, mesmos atalhos `Ctrl+\` e `<leader>T*`), **vim-illuminate** (`]]`/`[[` via `Snacks.words`),
  **nvim-notify** (`Snacks.notifier`), o override do **dressing.nvim** e o **mini.comment** (atalhos de comentário
  mantidos sobre o `gc` nativo)
- Removidos `docker-tools.lua` e `colorschemes.lua` (já cobertos pelo extra `lang.docker` e por
  `omarchy-themes.lua`), o extra `typescript.vtsls` duplicado e ferramentas do Mason/parsers do Treesitter que os
  extras já instalam
- Float, horizontal e vertical passaram a ser terminais independentes; o Snacks não tem `shade_terminals` nem
  `persist_size`/`persist_mode` do ToggleTerm

### 🐍 Python e Docker

- Novo resolvedor `lua/config/python.lua`: raiz do projeto e executáveis do venv (`VIRTUAL_ENV`, `.venv`, `venv`,
  `env`, inclusive `Scripts/` no Windows) a partir do arquivo aberto, usado por keymaps, Ruff (conform), Neotest,
  Overseer e terminais
- Neotest não força mais `-n auto` (exigia pytest-xdist) nem `--log-level DEBUG -vv`
- Docker Compose prefere `docker compose` (v2), cai no `docker-compose` legado e roda no diretório do compose file
  mais próximo (atalhos `<leader>D*`, template do Overseer e `<leader>Tl`)
- Indentação global de 2 espaços (padrão do LazyVim) e 4 em Python/htmldjango

### 🛠️ Correções e ajustes

- Hot reload de `autocmds.lua` não acumula mais timers de `checktime`
- Hot reload do tema compara `syntax_on` com `1` e não dispara `ColorScheme`/`VimEnter` artificiais
- Auto-instalação de LSP usa a API pública do mason-lspconfig, ignora pacote já em instalação e avisa em caso de
  falha
- `<leader>fR` usa `Snacks.rename` (avisa o LSP para atualizar imports); `<leader>fD` manda o arquivo para a lixeira
  quando `gio`/`trash` existe
- Themery, image.nvim e quicknote passaram a carregar sob demanda; o Themery não troca mais o tema em uso ao carregar
- Verificação periódica de atualizações do lazy.nvim desligada; exemplo de conexão SQL sem credencial
- `monokai-pro.nvim` passou a vir de `loctvl842/monokai-pro.nvim` (o fork `gthelding` saiu do GitHub e travava o
  boot tentando cloná-lo)
- Smoke tests dos terminais `<leader>T*`/`<C-\>` (posição, comando e cwd) e do hot reload do tema
  (`tests/smoke/`)

### 🎛️ UI

- Integrado o tema do Omarchy ao Neovim pelo link `lua/plugins/theme.lua` e pelo hot reload oficial
  (`LazyReload`), preservando plugins e atalhos pessoais. O tema do sistema prevalece no boot e nas
  trocas de tema do Omarchy; o Themery continua disponível para seleção manual durante a sessão.

- Reintroduzido o **legendary.nvim** como paleta de comandos complementar (`<leader>sL`), agora coexistindo com o
  **which-key** padrão do LazyVim em vez de substituí-lo — `<leader>?` continua sendo o Which-key de buffer

### 🩺 Compatibilidade com Neovim 0.12

- Removidos usos depreciados de `vim.loop`, `buffer` em opções de keymap e `float` em `vim.diagnostic.jump()`
- Restaurados `swapfile` e `writebackup`, evitando perda de recuperação após crash ou falha durante escrita
- O provider Python só é fixado quando o executável configurado existe; caminhos inválidos deixam de quebrar o
  healthcheck
- Providers remotos Node, Perl e Ruby foram desativados porque não há plugins que os utilizem; LSPs do Mason não
  dependem deles
- Download do dicionário migrou de `jobstart()` para `vim.system()` e publica o arquivo somente após sucesso
- Adicionado `:checkhealth nvim_config` para verificar versão, ferramentas externas, provider Python, Jupyter e debugpy
- `install.sh` agora valida o Neovim 0.12 e cria um provider isolado com `uv`, instalando `django-stubs` e
  `djangorestframework-stubs` nesse ambiente (não no venv de cada projeto)
- Auditoria de instalação passou a tratar `fd`, `unzip`, `tar` e `gzip` como requisitos obrigatórios, documentar as
  dependências opcionais por funcionalidade e instalar `ipykernel` no ambiente Jupyter isolado
- `quick-install.sh` agora delega ao instalador principal, eliminando o fluxo legado que orientava recriar plugins
  manualmente a partir do starter do LazyVim
- Substituído o `jupytext.nvim` antigo pela reescrita com healthcheck atual, caminho isolado do CLI e sincronização
  segura; Gitsigns não tenta mais anexar a buffers `.ipynb` incompatíveis
- `image.nvim` passou a usar o CLI do ImageMagick, eliminando a dependência redundante de LuaRocks e Lua 5.1

### 🐛 Debug e saúde de boot

- Ativado o extra oficial `lazyvim.plugins.extras.dap.core`; a configuração local agora estende apenas o adaptador
  Python e o perfil Django, preservando a UI, os atalhos, os sinais e a integração Mason do LazyVim
- Corrigida a relação entre `nvim-dap-ui` e `nvim-nio`, que podia quebrar o boot por ordem de carregamento
- Atalho do Django movido para `<leader>dPr`, sem sobrescrever `<leader>dj` e `<leader>dl` do DAP oficial
- Smoke test passou a isolar cache e estado em diretório temporário, evitando depender de permissões externas ao repo

### ⌨️ Atalhos

- `Alt+←` / `Alt+→` alternam entre as abas (buffers) do bufferline, como `Shift+h` / `Shift+l`
- Restaurado o **which-key.nvim** fornecido pelo LazyVim: `<Space>` volta a abrir o menu contextual de atalhos,
  `<leader>?` mostra os atalhos locais do buffer e `<C-w><Space>` ativa o modo contínuo de janelas
- O **legendary.nvim** deixou de substituir o which-key: ele sobrescrevia o comportamento padrão e não descobria
  automaticamente os atalhos declarados com `vim.keymap.set()` — agora é só uma paleta complementar em `<leader>sL`
  (ver seção UI), com esses atalhos registrados manualmente para exibição

### 🗒️ Notas (Quicknote)

- Adicionado o **quicknote.nvim** sob `<leader>N` (`<leader>n` já é o histórico de notificações): notas por projeto
  (`Na`/`No`/`Nl`/`Np`/`Nd`) e por arquivo/linha (`Nfa`/`Nfo`/`Nfl`/`Nfd`), com listagem com preview no Telescope
- Linhas com nota exibem o sinal 📝 na gutter, em vez de listar todas as notas ao abrir o Neovim
- Corrigido o `cmd = { "Telescope" }` do quicknote, que podia apagar o comando `:Telescope` real e fazer
  `<leader>ff`, `<leader>fr`, `<leader><space>` e `<leader>fg*` falharem com E492; uma spec guarda a invariante

### 🧪 Testes e tarefas

- **Overseer:** templates Django (`runserver`, `migrate`, `makemigrations`, `shell`) via `uv run`, visíveis em
  `<leader>rr` apenas quando há `manage.py` no diretório atual
- **Neotest:** pytest roda com `-n auto` — o projeto precisa ter **pytest-xdist** instalado — e a descoberta ignora
  `.git`, `.venv`, `.pytest_cache` e `__pycache__`

### 🔄 Buffers e LSP

- Auto-reload de arquivos alterados fora do Neovim ganhou um timer de `checktime` a cada 1s, pois o `CursorHold`
  não dispara enquanto se digita continuamente
- `lua/config/lsp_autoinstall.lua` instala automaticamente o servidor LSP ao abrir um filetype com um único
  candidato e nenhum instalado; com vários candidatos, apenas notifica e sugere `:LspInstall`

### 📚 Documentação e repositório

- `lazy-lock.json` voltou a ser versionado (saiu do `.gitignore`), permitindo `:Lazy restore` para as versões fixadas
- README, KEYBINDINGS, INSTALL, BACKUP-GUIDE e CLAUDE.md revisados conforme a configuração e os scripts atuais;
  INSTALL ganhou instruções para Arch/Garuda (`pacman`)
- Documentação adota o ruleset recomendado do markdownlint (MD013 em 120 colunas, MD024 `siblings_only`), sem erros
- `uninstall.sh` sugere reinstalar a partir da URL real do repositório, em vez de um placeholder

## 📦 Versão 2.3 - Claude Code, Jupyter, uv.nvim & Temas (09/08/2026)

### 🤖 Claude Code

- **claudecode.nvim** — bridge nativo com o CLI `claude` já autenticado, sob `<leader>a*`
  (toggle, focus, seleção de modelo, enviar buffer/seleção, aceitar/recusar diff)
- **which-key removido** em favor de **legendary.nvim**: paleta de comandos/keymaps
  pesquisável via Telescope (`<leader>?`), com auto-registro dos specs do lazy.nvim

### 📓 Jupyter (.ipynb)

- **jupytext.nvim** converte `.ipynb` ↔ markdown ao abrir/salvar
- **molten-nvim** executa células contra um kernel Jupyter real, output inline (`<leader>m*`)
- **image.nvim** + **luarocks.nvim** renderizam plots inline (backend Kitty — só funciona
  dentro do terminal Kitty; fora dele a execução de células segue normal, sem os plots)

### 🐍 uv.nvim

- Roda/gerencia projeto uv (`run`/`add`/`remove`/`sync`) sem sair do editor, sob `<leader>U`
  (prefixo default `<leader>x` colidia com Trouble e o core do LazyVim)

### 🎨 Temas

- **themery.nvim** — troca de colorscheme com live preview e persistência entre sessões
  (`<leader>uC`), toggle rápido claro/escuro (`<leader>uB`)
- Novos colorschemes: **Kanagawa**, **Gruvbox**, **Nightfox/Carbonfox** (além de Tokyo Night
  e Catppuccin já existentes)

### 🐛 Correções e limpeza

- **Colisão de keymap resolvida:** bindings de `themery`/listchars sob `<leader>u*`
  sobrescreviam os toggles core do `Snacks.toggle` (conceallevel, line number, wrap, spell) —
  movidos para `<leader>uC`/`<leader>uv`, duplicatas (`uw`/`us`/`ur`) removidas em favor dos
  defaults do LazyVim core
- Removido override morto de formatter do sqlfluff e parâmetro `desc` não usado em `ruff_action`
- Adicionado local de save do dadbod-ui
- **Ruff do venv priorizado sobre o Mason** no `conform` (`find_ruff()`: venv ativo → `.venv/`
  local → Mason/PATH como fallback) — evitava divergência de versão entre IDE e nvim
- `md_table_sep` integrado ao `conform` para alinhar separadores de tabela markdown (estilo
  PyCharm), pulando blocos de código e linhas de marcador de alinhamento
- **Hot-reload:** `options.lua`/`keymaps.lua`/`autocmds.lua` são re-executados via `dofile` no
  `BufWritePost`, aplicando mudanças sem reiniciar o nvim (`lua/plugins/*.lua` já hot-recarrega
  via `change_detection` do lazy.nvim)
- Dicionário bilíngue (PT-BR/EN) endurecido — ver seção `<leader>z*` no
  [KEYBINDINGS.md](KEYBINDINGS.md)

---

## 📦 Versão 2.2 - Ruff-First, Autocomplete & Cleanup (15/06/2026)

### 🐍 Ruff como ferramenta central (Python/Django)

- Ruff-LSP focado em **lint** (formatação saiu do LSP para evitar fonte dupla)
- **conform** é o dono da formatação: `ruff_format` + `ruff_organize_imports` no save
- Novos code actions sob demanda (buffer-local em Python):
  - `<leader>cR` - Ruff: Fix All
  - `<leader>co` - Ruff: Organize Imports

### ⌨️ Autocomplete (blink.cmp)

- Novo `lua/plugins/completion.lua`: ghost text inline, documentação automática, signature help e realce treesitter no
  menu de sugestões

### 🔭 Picker unificado no Telescope

- `vim.g.lazyvim_picker = "telescope"` → LazyVim passa a usar Telescope em **tudo** (inclusive internos como
  `gr`/`gd`/referências); o `snacks.picker` deixa de carregar
- Bloco custom do Telescope refatorado para **estender** os defaults do extra (sem `config`/dependência fzf redundantes
  — o extra já cuida disso)

### ➕ Novos plugins

- **Harpoon 2** - navegação rápida entre arquivos marcados (`<leader>h*`)
- **nvim-spectre** - search & replace no projeto com preview (`<leader>sr`)
- **oil.nvim** - editar diretórios como buffer (`-`)
- **nvim-treesitter-context** - cabeçalho fixo de classe/função (`<leader>ut`)

### 🐛 Correções e limpeza

- **Colisão de keymap resolvida:** terminal movido de `<leader>t*` para `<leader>T*` (não conflita mais com os testes,
  ex.: `<leader>tf` = Test: Run File)
- Removidos os overrides de LSP (`gd/gr/K/ca/cr`) que regrediam o LazyVim — voltam aos defaults (picker Telescope,
  buffer-local no `LspAttach`)
- **APIs deprecadas atualizadas (Neovim 0.12):** `vim.diagnostic.jump`, `gitsigns.nav_hunk`; removido `undo_stage_hunk`
  (agora `stage_hunk` alterna)
- Removido `mini.indentscope` (duplicava o `snacks.indent` do LazyVim)
- Override antigo do venv-selector removido (o extra do LazyVim já o configura)
- Docs `.md` de desenvolvimento removidas (LINE-LENGTH-FIX, COMMENT-TEST, TEST-GUIDE)

### 🔧 Arquivos modificados

- `lua/config/options.lua`, `lua/config/keymaps.lua`
- `lua/plugins/python-tools.lua`, `git-modern.lua`, `modern-ui.lua`, `test-runner.lua`
- Novos: `lua/plugins/completion.lua`, `lua/plugins/editor-extras.lua`
- Docs: README.md, KEYBINDINGS.md, CHANGELOG.md

---

## 📦 Versão 2.1 - Django Type Stubs & uv Support (20/05/2026)

### ✨ Novidades

#### 🗑️ Script de Desinstalação Completa

- **Novo script:** `uninstall.sh` para remover completamente o LazyVim
- Confirmação obrigatória antes de deletar
- Opção de backup automático antes da remoção
- Remove todos os diretórios do Neovim:
  - `~/.config/nvim` (configuração)
  - `~/.local/share/nvim` (plugins e dados)
  - `~/.local/state/nvim` (estado)
  - `~/.cache/nvim` (cache)
  - `~/.config/ruff` (configuração global)
- Opção para remover Django type stubs (se não forem usados em outros projetos)
- Instruções de restauração e reinstalação

#### 🐍 Django Type Stubs Instalados Automaticamente

- **Django type stubs** agora são instalados automaticamente pelo `install.sh`
- Pacotes instalados:
  - `django-stubs` - Type stubs para Django
  - `djangorestframework-stubs` - Type stubs para DRF
  - `django-types` - Type definitions adicionais
  - `django-stubs-ext` - Extensões para django-stubs
- Melhora **significativamente** a experiência do LSP (pyright/pylance) em projetos Django
- Detecção automática: só instala se ainda não estiver instalado

#### 🔧 Suporte Completo a uv (Python Package Manager)

- **venv-selector.nvim** agora configurado explicitamente para uv
- Detecção automática de `.venv` criado por uv
- Ordem de prioridade: **uv** → Poetry → .venv → venv → virtualenvwrapper
- Paths configurados:
  - Poetry: `~/.cache/pypoetry/virtualenvs`
  - Pipenv: `~/.local/share/virtualenvs`
  - Virtualenvwrapper: `~/workspace` (projetos MPRJ legados)
- Features habilitadas:
  - `auto_refresh` - Atualiza lista automaticamente
  - `show_python_version` - Mostra versão Python na seleção
  - `notify_user_on_activate` - Notifica ao trocar ambiente
- **Novo keybinding:** `<leader>cV` - Selecionar virtualenv (cached, mais rápido)

### 📝 Documentação Atualizada

- **KEYBINDINGS.md**: Adicionado `<leader>cV` (venv cached)
- **README.md**: Mencionado Django type stubs e suporte a uv
- **INSTALL.md**: Documentado instalação automática dos stubs

### 🔧 Arquivos Modificados

1. `install.sh` - Adicionada seção de instalação de Django type stubs
2. `lua/plugins/python-tools.lua` - Configuração explícita de uv no venv-selector
3. Documentação (KEYBINDINGS.md, README.md, INSTALL.md)

---

## Data: 20/05/2026

---

## 📦 NOVOS PLUGINS INSTALADOS

### 🐳 Docker & Docker Compose

- **dockerfile-language-server** - LSP para Dockerfiles
- **docker-compose-language-service** - LSP para docker-compose.yml
- **hadolint** - Linter para Dockerfiles
- Atalhos dedicados sob `<leader>D`

### 🌿 Git Moderno

- **Neogit** - Interface Git moderna (tipo Magit)
- **Diffview** - Visualizador de diffs avançado
- **GitSigns** (melhorado) - Integração Git inline
- Telescope Git pickers

### 🧪 Testes e Execução

- **Neotest** - Framework de testes moderno com UI
  - Adapter Python/pytest integrado
  - Debug de testes
  - Watch mode
- **Overseer** - Task runner para scripts
- **ToggleTerm** - Gerenciador de terminais
  - Python REPL
  - Docker logs
  - Lazygit integrado

### 🎨 UI/UX Moderna

- **Noice** - UI moderna para mensagens, cmdline, popupmenu
- **Notify** - Notificações bonitas
- **Dressing** - Melhora interfaces vim.ui
- **Which-key** (melhorado) - Ajuda de keybindings
- **Illuminate** - Destaca referências sob cursor
- **Mini.indentscope** - Guias de indentação animadas
- **Colorizer** - Mostra cores no código
- **Telescope** (melhorado) - Busca fuzzy otimizada
- **Trouble** - Lista de diagnósticos moderna

---

## 🗂️ ARQUIVOS CRIADOS/MODIFICADOS

### ✨ Novos Arquivos

1. `/lua/plugins/docker-tools.lua` - Suporte Docker completo
2. `/lua/plugins/git-modern.lua` - Git moderno (Neogit, Diffview)
3. `/lua/plugins/test-runner.lua` - Testes e task runner (Neotest, Overseer, ToggleTerm, Trouble)
4. `/lua/plugins/modern-ui.lua` - Melhorias UI/UX (Noice, Notify, Dressing, Telescope, etc)
5. `/KEYBINDINGS.md` - Guia completo de keybindings
6. `/CHANGELOG.md` - Este arquivo

### 🔧 Arquivos Modificados

1. `/lazyvim.json` - Adicionado SQL extra
2. `/lua/config/keymaps.lua` - **COMPLETAMENTE REFEITO**
   - Ctrl+/ para comentar (antes: Ctrl+Space)
   - Atalhos Docker (`<leader>D`)
   - Atalhos Git melhorados
   - Window management
   - Buffer management
   - Edição moderna (Alt+j/k, jk/kj para ESC, etc)
3. `/lua/config/options.lua` - Diagnósticos melhorados
4. `/lua/config/autocmds.lua` - Auto-format on save
5. `/lua/plugins/python-tools.lua` - Atualizado (Ruff + Mypy)
6. `/lua/plugins/mason-tools.lua` - Atualizado com todas ferramentas
7. `/lua/plugins/sql-tools.lua` - Mantido

---

## ⌨️ MUDANÇAS DE KEYBINDINGS

### 🔄 Alterações Principais

- **Comentar:** `Ctrl+Space` ➜ `Ctrl+/` (mais padrão)
  - Alternativa: `Ctrl+_` (compatibilidade terminal)
- **Salvar:** Adicionado `Ctrl+s` (todos os modos)
- **Escape Insert:** `jk` ou `kj` (além do ESC)

### ➕ Novos Atalhos

#### 🐳 Docker (`<leader>D`)

- `Du` - docker-compose up -d
- `Dd` - docker-compose down
- `Dr` - docker-compose restart
- `Dl` - docker-compose logs -f
- `Db` - docker-compose build
- `DB` - docker-compose build --no-cache
- `Dp` - docker ps
- `Di` - docker images
- `Ds` - docker system prune
- `De` - docker exec -it (interativo)

#### 🌿 Git (`<leader>g`)

- `gg` - Neogit open
- `gc` - Neogit commit
- `gp` - Neogit push
- `gP` - Neogit pull
- `gd` - Diffview open
- `gD` - Diffview close
- `gh` - File history
- `gH` - Project history
- `gs` - Stage hunk
- `gr` - Reset hunk
- `gS` - Stage buffer
- `gR` - Reset buffer
- `gu` - Undo stage
- `gv` - Preview hunk
- `gb` - Blame line
- `gB` - Toggle blame
- `]h`/`[h` - Next/prev hunk

#### 🧪 Testes (`<leader>t`)

- `tt` - Test nearest
- `tf` - Test file
- `tT` - Test all
- `ts` - Toggle summary
- `to` - Show output
- `tO` - Toggle output panel
- `tS` - Stop test
- `tw` - Toggle watch
- `td` - Debug test
- `tf` - Terminal float
- `th` - Terminal horizontal
- `tv` - Terminal vertical
- `tp` - Python REPL terminal
- `tl` - Docker logs terminal
- `tg` - Lazygit terminal

#### ⚙️ Task Runner (`<leader>r`)

- `rr` - Run task
- `rt` - Toggle task list
- `ri` - Task info
- `ra` - Task action

#### 💻 Terminal

- `Ctrl+\` - Toggle terminal

#### 🪟 Window Management (`<leader>w`)

- `wv` - Split vertical
- `wh` - Split horizontal
- `we` - Equal size
- `wx` - Close
- `Ctrl+h/j/k/l` - Navigate windows
- `Ctrl+arrows` - Resize

#### 📄 Buffers (`<leader>b`)

- `bd` - Delete buffer
- `bD` - Delete all except current
- `Shift+h/l` - Prev/next buffer
- `[b`/`]b` - Prev/next buffer

#### 🔍 Telescope (`<leader>f`)

- `ff` - Find files
- `fr` - Recent files
- `fg` - Live grep
- `fw` - Grep word
- `fh` - Help tags
- `fk` - Keymaps
- `fc` - Commands
- `fs` - Document symbols
- `fS` - Workspace symbols
- `fd` - Diagnostics
- `fgc` - Git commits
- `fgb` - Git branches
- `fgs` - Git status
- `fgh` - Git stash

#### 🚨 Trouble (`<leader>x`)

- `xx` - Diagnostics
- `xX` - Buffer diagnostics
- `xL` - Location list
- `xQ` - Quickfix
- `xs` - Symbols
- `xl` - LSP defs/refs

#### ⚡ Toggles (`<leader>u`)

- `uw` - Toggle wrap
- `us` - Toggle spell
- `ul` - Toggle list chars
- `ur` - Toggle relative numbers
- `un` - Dismiss notifications

#### 📝 Edição Moderna

- `Alt+j/k` - Move line down/up
- `v` then `p` - Paste without yank
- `Ctrl+a` - Select all
- `<`/`>` (visual) - Indent (keeps selection)

---

## 🛠️ FERRAMENTAS INSTALADAS (MASON)

### Python

- pyright ✓
- ruff ✓
- mypy ✓
- debugpy ✓

### Docker

- dockerfile-language-server ✓
- docker-compose-language-service ✓
- hadolint ✓

### SQL

- sqlfluff ✓

### Markdown

- marksman ✓
- markdownlint-cli2 ✓
- markdown-toc ✓

### JSON/YAML

- json-lsp ✓
- yaml-language-server ✓

### Shell

- bash-language-server ✓
- shfmt ✓
- shellcheck ✓

### Geral

- stylua ✓

---

## 🎯 FUNCIONALIDADES PRINCIPAIS

### 1. 🐍 Python/Django Completo

- Ruff (lint + format, line-length 120)
- Mypy (type checking estrito)
- Pyright (LSP features)
- Debug com DAP
- Neotest para testes
- Django management commands

### 2. 🐳 Docker Workflow Completo

- LSP para Dockerfile e docker-compose
- Linting com hadolint
- Atalhos para todas operações comuns
- Terminal integrado para logs
- Exec interativo em containers

### 3. 🌿 Git Moderno e Fácil

- Neogit (interface tipo Magit)
- Diffview (diffs lindos)
- GitSigns (hunks inline)
- Telescope Git pickers
- Lazygit integrado

### 4. 🧪 Testes Profissionais

- Neotest com UI
- Run/Debug testes
- Watch mode
- Output em tempo real
- Integração com DAP

### 5. ⚙️ Task Runner

- Overseer para scripts
- Templates customizáveis
- Execução assíncrona
- Output tracking

### 6. 💻 Terminais Modernos

- ToggleTerm com float/split
- Python REPL dedicado
- Docker logs dedicado
- Lazygit dedicado
- Toggle com Ctrl+\

### 7. 🎨 UI/UX de Última Geração

- Noice (mensagens lindas)
- Notify (notificações)
- Dressing (inputs bonitos)
- Illuminate (destaque de referências)
- Colorizer (cores inline)
- Trouble (diagnósticos organizados)

### 8. 🔍 Busca Poderosa

- Telescope otimizado
- FZF nativo
- Pickers Git
- Symbols/Diagnostics
- Keymaps/Commands

---

## 📋 COMO TESTAR

### 1. Reiniciar Neovim

```bash
# Feche qualquer instância do Neovim e abra novamente
nvim
```

### 2. Sincronizar Plugins

```vim
:Lazy sync
```

Aguarde todos os plugins serem instalados/atualizados.

### 3. Instalar Ferramentas

```vim
:Mason
```

Verifique se todas as ferramentas listadas acima estão instaladas (✓). Se não, selecione e pressione `i` para instalar.

### 4. Verificar LSPs

Abra um arquivo Python:

```vim
:e test.py
:LspInfo
```

Deve mostrar: `pyright` e `ruff` ativos.

### 5. Testar Comentários

- Modo Normal: `Ctrl+/` em uma linha
- Modo Visual: Selecione linhas, `Ctrl+/`

### 6. Testar Git

```vim
:Neogit
```

Ou use `<Space>gg`

### 7. Testar Docker

Em um projeto com docker-compose.yml:

```vim
<Space>Du     " docker-compose up -d
<Space>Dl     " docker-compose logs -f
```

### 8. Testar Testes

Em um arquivo de teste Python:

```vim
<Space>tt     " Rodar teste sob cursor
<Space>ts     " Abrir summary
```

### 9. Testar Terminal

```vim
Ctrl+\        " Toggle terminal
<Space>tp     " Python REPL
<Space>tg     " Lazygit
```

### 10. Testar Telescope

```vim
<Space>ff     " Buscar arquivos
<Space>fg     " Live grep
<Space>fk     " Ver todos keybindings
```

### 11. Ver Ajuda de Keybindings

```vim
<Space>       " Aguarde 1 segundo - Which-key aparece
<Space>fk     " Telescope keymaps
:e ~/.config/nvim/KEYBINDINGS.md
```

---

## ⚠️ POSSÍVEIS PROBLEMAS

### Ctrl+/ não funciona

**Causa:** Alguns terminais não capturam Ctrl+/

**Solução:**

- Use `Ctrl+_` (alternativa configurada)
- Ou use `gcc` (padrão LazyVim)

### Plugins não carregam

**Solução:**

```vim
:Lazy restore
:Lazy clean
:Lazy sync
```

### LSP não ativa

**Solução:**

```vim
:LspInfo
:LspRestart
:Mason
```

Reinstale as ferramentas.

### Neotest não encontra testes

**Solução:**

- Certifique-se que pytest está instalado no venv
- Ative o venv correto: `<Space>cv`

### Lazygit não abre

**Solução:** Instale lazygit no sistema:

```bash
# Arch/Garuda
yay -S lazygit

# Ubuntu/Debian
sudo apt install lazygit
```

---

## 🎓 PRÓXIMOS PASSOS

### 1. Personalize

- Edite cores em `:Lazy` → busque por "colorscheme"
- Ajuste keybindings em `~/.config/nvim/lua/config/keymaps.lua`
- Configure databases em `~/.config/nvim/lua/plugins/sql-tools.lua`

### 2. Aprenda

- Leia `KEYBINDINGS.md` completo
- Use `<Space>fk` para explorar keybindings
- Use `<Space>` e aguarde para ver opções

### 3. Explore Plugins

- `:Lazy` - Ver todos plugins instalados
- `:Mason` - Ver ferramentas disponíveis
- `:Telescope` - Ver todos pickers

### 4. Documentação

- `:h nvim` - Ajuda Neovim
- `:h lazy.nvim` - Ajuda Lazy
- `:h telescope` - Ajuda Telescope
- [LazyVim Docs](https://www.lazyvim.org/)

---

## 📊 COMPARAÇÃO ANTES vs DEPOIS

| Funcionalidade | Antes             | Depois                         |
| -------------- | ----------------- | ------------------------------ |
| Comentar       | Ctrl+Space        | Ctrl+/ ✨                      |
| Git            | Básico (gitsigns) | Neogit + Diffview + Lazygit ✨ |
| Testes         | Manual            | Neotest com UI ✨              |
| Docker         | Nenhum            | Completo (LSP + atalhos) ✨    |
| Terminal       | :terminal         | ToggleTerm + especializados ✨ |
| Task Runner    | Nenhum            | Overseer ✨                    |
| UI             | Padrão            | Noice + Notify + Dressing ✨   |
| Diagnósticos   | Lista             | Trouble ✨                     |
| Busca          | Básica            | Telescope otimizado ✨         |
| Keybindings    | ~30               | 150+ ✨                        |
| Plugins        | ~40               | ~60 ✨                         |

---

## 🎉 CONCLUSÃO

Seu Neovim agora é um **IDE moderno completo** com:

✅ Suporte profissional a Python/Django  
✅ Workflow Docker integrado  
✅ Git moderno e visual  
✅ Testes com UI  
✅ Task runner  
✅ Terminais especializados  
✅ Interface linda  
✅ 150+ keybindings produtivos

**Aproveite!** 🚀

---

## 📝 MANUTENÇÃO

### Atualizar Plugins

```vim
:Lazy sync
```

### Atualizar Ferramentas

```vim
:Mason
u (para atualizar tudo)
```

### Verificar Saúde

```vim
:checkhealth
```

### Backup

Seu config está em: `~/.config/nvim/` Faça backup regular ou use Git para versionar.

---

**Criado em:** 20/05/2026  
**Versão:** 2.0 - Modern Complete Edition
