# 🚀 LazyVim - Guia de Keybindings Modernos

## 📝 Legenda

- `<leader>` = `Space` (tecla líder)
- `<C-x>` = Ctrl + x
- `<A-x>` = Alt + x
- `<S-x>` = Shift + x

---

## 🎯 BÁSICO E ESSENCIAL

### Comentários

- `Ctrl+/` - Comentar/descomentar linha (Normal/Visual/Insert)
- `Ctrl+_` - Alternativa (alguns terminais)
- `Alt+/` - Alternativa (Normal/Visual/Insert)
- `<leader>/` - Alternativa (Normal/Visual; substitui o grep do LazyVim nesse atalho)

### Salvar e Sair

- `Ctrl+s` - Salvar arquivo
- `<leader>qq` - Sair de tudo
- `<leader>qQ` - Sair de tudo (forçado)

### Edição Rápida

- `jk` ou `kj` - Sair do modo Insert
- `<` / `>` (Visual) - Indentar (mantém seleção)
- `Alt+j` / `Alt+k` - Mover linha/seleção para baixo/cima
- `v` depois `p` - Colar sem sobrescrever register
- `Ctrl+a` - Selecionar tudo
- `<Esc>` - Limpar highlight de busca
- `<leader>so` - Recarregar (`source`) o arquivo atual

### Clipboard do Sistema

- `Ctrl+c` - Copiar seleção (Visual) ou linha atual (Normal) para o clipboard
- `Ctrl+v` - Colar do clipboard (Normal/Visual/Insert)

> Como `Ctrl+v` virou colar, o Visual Block fica em `Ctrl+q`.

---

## 🪟 GERENCIAMENTO DE JANELAS

### Dividir Janelas

- `<leader>wv` - Dividir verticalmente
- `<leader>wh` - Dividir horizontalmente
- `<leader>we` - Igualar tamanho das divisões
- `<leader>wx` - Fechar janela atual

### Navegar Entre Janelas

- `Ctrl+h` - Ir para janela esquerda
- `Ctrl+j` - Ir para janela inferior
- `Ctrl+k` - Ir para janela superior
- `Ctrl+l` - Ir para janela direita

### Redimensionar Janelas

- `Ctrl+↑` - Aumentar altura
- `Ctrl+↓` - Diminuir altura
- `Ctrl+←` - Diminuir largura
- `Ctrl+→` - Aumentar largura

---

## 📄 GERENCIAMENTO DE BUFFERS

### Navegar

- `Shift+h`, `Alt+←` ou `[b` - Buffer anterior
- `Shift+l`, `Alt+→` ou `]b` - Próximo buffer
- `<leader><space>` - Listar buffers (Telescope)

### Fechar

- `<leader>bd` - Fechar o buffer atual preservando os splits (Snacks)
- `<leader>bD` - Fechar os outros buffers preservando o atual (confirma alterações não salvas)

---

## 🔍 TELESCOPE (BUSCA)

> **Picker unificado:** o Telescope é usado em tudo, inclusive nos internos do LazyVim (`gr`, `gd`, referências). Além
> dos atalhos abaixo, o LazyVim também expõe o esquema `<leader>s*` (ex.: `<leader>sg` grep, `<leader>sk` keymaps,
> `<leader>sw` palavra) — descubra com `<Space>` + Which-key.

### Descobrir atalhos (padrão LazyVim)

- `<Space>` + aguardar - Exibir os próximos atalhos disponíveis no Which-key
- `<leader>?` - Exibir os atalhos locais do buffer no Which-key
- `<C-w><Space>` - Abrir o modo contínuo de gerenciamento de janelas no Which-key
- `<leader>sL` - Abrir a paleta de comandos Legendary (busca fuzzy de keymaps/comandos, complementa o Which-key)

### Arquivos e Navegação

- `<leader>ff` - Buscar arquivos
- `<leader>fr` - Arquivos recentes
- `<leader>fg` - Busca global (live grep)
- `<leader>fw` - Buscar palavra sob cursor
- `<leader>fh` - Buscar ajuda (help tags)
- `<leader>fk` - Buscar keybindings
- `<leader>fc` - Buscar comandos

### Símbolos e Código

- `<leader>fs` - Símbolos do documento
- `<leader>fS` - Símbolos do workspace
- `<leader>fd` - Diagnósticos

### Git (Telescope)

- `<leader>fgc` - Commits
- `<leader>fgb` - Branches
- `<leader>fgs` - Status
- `<leader>fgh` - Stash

---

## 🐍 PYTHON / DJANGO

### Python Básico

- `<leader>pr` - Python REPL
- `<leader>pf` - Executar arquivo Python
- `<leader>cv` - Selecionar virtualenv (detecta uv, Poetry, venv, etc)

### Ruff (lint + format + imports)

- `<leader>cR` - Ruff: Fix All (aplica todas as correções automáticas)
- `<leader>co` - Ruff: Organize Imports
- Formatação e organização de imports rodam automaticamente no salvar (conform)

### Django Management

- `<leader>pR` - `runserver`
- `<leader>pM` - `makemigrations`
- `<leader>pm` - `migrate`
- `<leader>ps` - `shell`
- `<leader>pt` - `test`
- `<leader>pc` - `collectstatic`
- `<leader>pC` - `createsuperuser`

### Debug (DAP)

- `<leader>db` - Toggle breakpoint
- `<leader>dc` - Executar/continuar
- `<leader>dO` - Step over
- `<leader>di` - Step into
- `<leader>do` - Step out
- `<leader>dr` - Alternar REPL
- `<leader>du` - Alternar a interface do DAP
- `<leader>dPt` - Debug do método Python
- `<leader>dPc` - Debug da classe Python
- `<leader>dPr` - Executar Django `runserver` com debugger

---

## 🐳 DOCKER / DOCKER COMPOSE

### Docker Compose

> Usa `docker compose` (v2) quando disponível, com `docker-compose` como fallback, e roda no diretório do compose file
> mais próximo do arquivo aberto.

- `<leader>Du` - `docker compose up -d`
- `<leader>Dd` - `docker compose down`
- `<leader>Dr` - `docker compose restart`
- `<leader>Dl` - `docker compose logs -f` (terminal)
- `<leader>Db` - `docker compose build`
- `<leader>DB` - `docker compose build --no-cache`

### Docker Direto

- `<leader>Dp` - `docker ps` (listar containers)
- `<leader>Di` - `docker images` (listar imagens)
- `<leader>Ds` - `docker system prune -f`
- `<leader>De` - `docker exec -it` (entrar em container)

---

## 🧪 TESTES (NEOTEST)

Os atalhos abaixo atendem Python, Go e Rust. Em Rust, aguarde a indexação do projeto pelo rust-analyzer.

### Executar Testes

- `<leader>tt` - Testar função/método sob cursor
- `<leader>tf` - Testar arquivo atual
- `<leader>tT` - Testar tudo (projeto)
- `<leader>tr` - Testar sob cursor e abrir o output
- `<leader>tF` - Testar arquivo e abrir o output
- `<leader>td` - Debug teste sob cursor
- `]t` / `[t` - Próximo/anterior teste com falha

### UI de Testes

- `<leader>ts` - Toggle summary (painel)
- `<leader>to` - Mostrar output
- `<leader>tO` - Toggle output panel
- `<leader>tS` - Parar testes
- `<leader>tw` - Toggle watch mode

---

## ⚙️ TASK RUNNER (OVERSEER)

- `<leader>rr` - Executar task
- `<leader>rt` - Toggle task list
- `<leader>ri` - Info sobre tasks
- `<leader>ra` - Ações de task
- `<leader>rl` - Carregar bundle de tasks
- `<leader>rs` - Salvar bundle de tasks

> Em projetos Django (com `manage.py` no diretório atual), `<leader>rr` também lista os templates
> `user.django_runserver`, `user.django_migrate`, `user.django_makemigrations` e `user.django_shell`.

---

## 🎯 HARPOON (NAVEGAÇÃO RÁPIDA)

Marque arquivos e salte entre eles instantaneamente.

- `<leader>ha` - Adicionar arquivo atual à lista
- `<leader>hh` - Abrir menu rápido (quick menu)
- `<leader>hp` / `<leader>hn` - Arquivo anterior / próximo
- `<leader>h1`..`<leader>h4` - Saltar direto para o arquivo 1–4

---

## 🔁 SEARCH & REPLACE NO PROJETO (SPECTRE)

- `<leader>sr` - Abrir grug-far (substituição no projeto, com preview/regex)
- `<leader>sr` (Visual) - Substituir a seleção no projeto

---

## 📂 OIL (EDITAR DIRETÓRIO COMO BUFFER)

- `-` - Abrir o diretório pai como buffer (criar/renomear/mover arquivos)
- `q` (dentro do Oil) - Fechar

> O explorer padrão (neo-tree) continua em `<leader>e`.

---

## 💻 TERMINAL (TOGGLETERM)

> Prefixo **`<leader>T`** (maiúsculo) para não colidir com os testes em `<leader>t`.

### Abrir/Fechar

- `Ctrl+\` - Toggle terminal
- `<leader>Tf` - Terminal flutuante
- `<leader>Th` - Terminal horizontal
- `<leader>Tv` - Terminal vertical

### Terminais Especiais

- `<leader>Tp` - Python REPL (terminal)
- `<leader>Tl` - Docker logs (terminal)
- `<leader>Tg` - Lazygit (terminal)

---

## 🌿 GIT (MODERNO)

### Neogit (Interface Git)

- `<leader>gg` - Abrir Neogit
- `<leader>gc` - Commit
- `<leader>gp` - Push
- `<leader>gP` - Pull

### Diffview

- `<leader>gd` - Abrir diff
- `<leader>gD` - Fechar diff
- `<leader>gh` - Histórico do arquivo atual
- `<leader>gH` - Histórico do projeto

### GitSigns (Hunks)

- `]h` / `[h` - Próximo/anterior hunk
- `<leader>gs` - Stage/unstage hunk (alterna; no Visual, só as linhas selecionadas)
- `<leader>gr` - Reset hunk (no Visual, só as linhas selecionadas)
- `<leader>gS` - Stage buffer inteiro
- `<leader>gR` - Reset buffer inteiro
- `<leader>gv` - Preview hunk
- `<leader>gb` - Blame line (full)
- `<leader>gB` - Toggle blame inline

---

## 🔧 LSP (LANGUAGE SERVER)

> Fornecidos pelo LazyVim no `LspAttach` (buffer-local, ativos só quando há LSP), usando o Telescope como picker para
> definições/referências.

### Navegação

- `gd` - Go to Definition (Telescope)
- `gD` - Go to Declaration
- `gI` - Go to Implementation
- `gr` - Go to References (Telescope)
- `gy` - Go to Type Definition
- `K` - Hover documentation

### Ações

- `<leader>ca` - Code action
- `<leader>cr` - Rename symbol
- `<leader>cf` - Format file (conform → Ruff em Python; estilo PyCharm, assíncrono, em web/markdown sem Prettier)
- `<C-A-l>` - Format file (mesmo que `<leader>cf`, padrão JetBrains — funciona também no Insert)
- `<C-A-/>` - Format file (mesmo que `<C-A-l>`)
- `<leader>fm` - Format file (atalho alternativo)

---

## ⌨️ AUTOCOMPLETE (BLINK.CMP)

No modo Insert, enquanto o menu de sugestões está aberto:

- `<C-Space>` - Abrir/forçar o menu de completion
- `<Tab>` / `<S-Tab>` - Próxima / anterior sugestão (e pula snippets)
- `<CR>` ou `<C-y>` - Confirmar sugestão
- `<C-e>` - Fechar o menu
- `<C-b>` / `<C-f>` - Rolar a janela de documentação
- Ghost text inline mostra a sugestão atual; docs e assinatura aparecem automaticamente

---

## 🚨 DIAGNÓSTICOS E ERROS

### Navegação

- `]d` / `[d` - Próximo/anterior diagnóstico
- `]e` / `[e` - Próximo/anterior erro
- `<leader>cd` - Mostrar diagnóstico da linha

### Trouble (Lista)

- `<leader>xx` - Diagnósticos (projeto)
- `<leader>xX` - Diagnósticos (buffer)
- `<leader>xL` - Location list
- `<leader>xQ` - Quickfix list
- `<leader>xs` - Símbolos
- `<leader>xl` - LSP definitions/references

---

## 📁 ARQUIVOS

### Operações Básicas

- `<leader>fn` - Novo arquivo
- `<leader>fR` - Renomear arquivo (avisa o LSP para atualizar imports)
- `<leader>fD` - Deletar arquivo (vai para a lixeira quando `gio`/`trash` existe)
- `<leader>fo` - Abrir a pasta do arquivo no gerenciador de arquivos (`xdg-open`; o `gx` nativo abre o caminho sob o
  cursor, não a pasta)

---

## ⚡ TOGGLES E OPÇÕES

- `<leader>uw` - Toggle line wrap (LazyVim core)
- `<leader>us` - Toggle spell check (LazyVim core)
- `<leader>ul` - Toggle line number (LazyVim core)
- `<leader>ur` - Toggle relative numbers (LazyVim core)
- `<leader>uc` - Toggle conceal level (LazyVim core)
- `<leader>uv` - Toggle list chars (view whitespace)
- `<leader>uR` - Ligar/desligar o rastro do cursor
- `<leader>uC` - Themery: trocar colorscheme (live preview)
- `<leader>uB` - Alternar tema claro/escuro na sessão (catppuccin-latte / tokyonight-moon)
- `<leader>ut` - Toggle Treesitter Context (cabeçalho fixo de classe/função)
- `<leader>un` - Dismiss notifications

---

## 📖 DICIONÁRIO DE SIGNIFICADOS

- `<leader>zd` — escolher entre português brasileiro e inglês
- `<leader>zp` — consultar no Wikcionário em português
- `<leader>ze` — consultar no Wiktionary em inglês

Os atalhos usam a palavra sob o cursor ou o texto selecionado e abrem a definição no navegador padrão.

---

## 🗒️ NOTAS (QUICKNOTE)

> Prefixo **`<leader>N`** (maiúsculo): `<leader>n` já é o histórico de notificações do LazyVim. Linhas com nota exibem o
> sinal 📝 na gutter.

### Projeto

- `<leader>Na` - Adicionar nota
- `<leader>No` - Abrir nota
- `<leader>Nl` - Listar notas
- `<leader>Np` - Listar notas com preview (Telescope)
- `<leader>Nd` - Deletar nota

### Arquivo/Linha

- `<leader>Nfa` - Adicionar nota na linha
- `<leader>Nfo` - Abrir nota da linha
- `<leader>Nfl` - Listar notas do arquivo
- `<leader>Nfd` - Deletar nota da linha

---

## 🎨 INTERFACE

### Noice (Messages)

- `<leader>sn` - Ver todas mensagens (Telescope)
- `<leader>sN` - Última mensagem
- `<leader>sh` - Histórico

### Illuminate (Highlight)

- `]]` - Próxima referência
- `[[` - Referência anterior

---

## 🤖 CLAUDE CODE (claudecode.nvim)

Bridge com o CLI `claude` já autenticado.

- `<leader>ac` - Toggle painel Claude
- `<leader>af` - Focus no painel Claude
- `<leader>am` - Selecionar modelo
- `<leader>ab` - Adicionar buffer atual ao contexto
- `<leader>as` - Enviar seleção (modo visual)
- `<leader>aa` - Aceitar diff
- `<leader>ad` - Recusar diff

---

## 🐑 HERDR (herdr-nvim)

Anotações de código enviadas ao agente no pane vizinho do herdr. O prefixo é `<leader>H`, porque `<leader>a` é do
claudecode.nvim e `<leader>h` é do Harpoon. A barra lateral e o seletor ficam no herdr (`prefix+e` e `prefix+o`).

- `<leader>Hc` - Comentar linha/seleção
- `<leader>Hl` - Listar comentários (`⏎` edita, `d` apaga)
- `<leader>Hs` - Colar os comentários no input do agente
- `<leader>HS` - Enviar os comentários ao agente (submete)
- `<leader>Hi` - Inserir `arquivo:linha` no cursor do agente

---

## 🐍 PYTHON (uv.nvim)

Prefixo `<leader>U` (o default `<leader>x` colide com Trouble e o core do LazyVim). Ativo apenas em buffers `python`.

- `<leader>U` - Menu de comandos UV (picker)
- `<leader>Ur` - UV Run Current File
- `<leader>Us` - UV Run Selection (modo visual)
- `<leader>Uf` - UV Run Function
- `<leader>Ue` - UV Environment (seletor de venv)
- `<leader>Ui` - UV Init (novo projeto)
- `<leader>Ua` - UV Add Package
- `<leader>Ud` - UV Remove Package
- `<leader>Uc` - UV Sync Packages
- `<leader>UC` - UV Sync (all extras/groups/packages)

---

## 📓 JUPYTER (.ipynb)

`jupytext.nvim` converte `.ipynb` ↔ markdown automaticamente ao abrir/salvar. `molten-nvim` executa células contra um
kernel Jupyter real. Ativo em `python`, `markdown` e `quarto`. Renderização de imagem (plots) só funciona no terminal
Kitty.

- `<leader>mi` - Molten: Init Kernel
- `<leader>me` - Molten: Evaluate Operator
- `<leader>ml` - Molten: Evaluate Line
- `<leader>mr` - Molten: Re-evaluate Cell
- `<leader>mv` - Molten: Evaluate Visual (modo visual)
- `<leader>mo` - Molten: Show Output
- `<leader>mh` - Molten: Hide Output
- `<leader>md` - Molten: Delete Cell
- `<leader>mx` - Molten: Interrupt
- `<leader>mR` - Molten: Restart Kernel

---

## 🔑 DICAS RÁPIDAS

### Modos Vim

- `i` - Insert mode
- `v` - Visual mode
- `V` - Visual line mode
- `Ctrl+q` - Visual block mode (`Ctrl+v` está mapeado para colar)
- `:` - Command mode

### Movimentação Rápida

- `gg` - Topo do arquivo
- `G` - Final do arquivo
- `0` - Início da linha
- `$` - Fim da linha
- `w` - Próxima palavra
- `b` - Palavra anterior
- `{` / `}` - Parágrafo anterior/próximo

### Busca

- `/` - Buscar para frente
- `?` - Buscar para trás
- `n` - Próximo resultado
- `N` - Resultado anterior
- `*` - Buscar palavra sob cursor

---

## 🎓 COMANDOS ÚTEIS

### Ex Commands (modo `:`)

```vim
:Mason                  " Gerenciar LSPs/ferramentas
:Lazy                   " Gerenciar plugins
:LspInfo                " Info sobre LSPs ativos
:checkhealth            " Verificar saúde do Neovim
:so %                   " Source arquivo atual
:messages               " Ver mensagens antigas
:Telescope              " Abrir Telescope
:h <termo>              " Ajuda sobre termo
```

---

## 📚 RECURSOS

- LazyVim docs: <https://www.lazyvim.org/>
- Telescope: <https://github.com/nvim-telescope/telescope.nvim>
- Neogit: <https://github.com/NeogitOrg/neogit>
- Neotest: <https://github.com/nvim-neotest/neotest>
- Which-key: aperte `<Space>` e espere para ver as opções disponíveis!

---

**💡 Dica:** Use `<leader>fk` para buscar keybindings em tempo real no Telescope!

**🔥 Atalho Favorito:** `<Space>` + aguarde = Which-key mostra todas opções!
