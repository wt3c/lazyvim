-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Format-on-save: gerenciado pelo conform.nvim (configurado em plugins/formatting.lua)
-- Linting: gerenciado pelo nvim-lint (configurado em plugins/markdown-tools.lua e python-tools.lua)
-- Ambos sao inicializados automaticamente pelo LazyVim -- nao e necessario duplicar aqui.
--
-- LSP: instalacao automatica ao abrir arquivo sem servidor instalado (config/lsp_autoinstall.lua)
require("config.lsp_autoinstall")

-- Rastro visual do cursor (config/cursor_animation.lua)
require("config.cursor_animation").setup()

-- Indent guides em cores discretas, recalculadas a cada tema (config/indent_colors.lua)
require("config.indent_colors").setup()

-- Auto-reload: recarregar buffers quando arquivos sao modificados externamente
local auto_reload_group = vim.api.nvim_create_augroup("auto_reload_files", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "WinEnter", "CursorHold", "CursorHoldI" }, {
  group = auto_reload_group,
  callback = function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})

-- CursorHold so dispara apos 'updatetime' sem nenhuma tecla pressionada -- se o
-- usuario estiver digitando continuamente numa janela sem trocar de foco/buffer,
-- o timer nunca dispara e o reload so acontece quando ele eventualmente sair do
-- buffer. Um timer libuv independente garante o checktime periodico mesmo nesse caso.
-- O handle fica em _G para que o hot-reload deste arquivo feche o timer anterior
-- em vez de acumular um timer novo a cada :w.
local previous_timer = _G.__nvim_config_checktime_timer
if previous_timer and not previous_timer:is_closing() then
  previous_timer:stop()
  previous_timer:close()
end
local checktime_timer = vim.uv.new_timer()
_G.__nvim_config_checktime_timer = checktime_timer
checktime_timer:start(
  1000,
  1000,
  vim.schedule_wrap(function()
    if vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end)
)

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = auto_reload_group,
  callback = function()
    if not checktime_timer:is_closing() then
      checktime_timer:stop()
      checktime_timer:close()
    end
  end,
})

-- Indentação: 2 espaços global (padrão do LazyVim); 4 em Python/Django templates (PEP 8).
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_indent", { clear = true }),
  pattern = { "python", "htmldjango" },
  callback = function()
    vim.opt_local.shiftwidth = 4
    vim.opt_local.tabstop = 4
    vim.opt_local.softtabstop = 4
  end,
})

-- Hot-reload: re-executa options/keymaps/autocmds ao salvar, sem precisar
-- reiniciar o nvim. lua/plugins/*.lua ja e recarregado automaticamente pelo
-- lazy.nvim (change_detection.enabled = default do LazyVim) -- nao duplicar aqui.
-- lazy.lua/init.lua ficam de fora: fazem bootstrap do lazy.nvim e nao sao
-- seguros de re-executar em quente (duplicariam o setup).
vim.api.nvim_create_autocmd("BufWritePost", {
  group = vim.api.nvim_create_augroup("config_hot_reload", { clear = true }),
  pattern = vim.fn.stdpath("config") .. "/lua/config/*.lua",
  callback = function(ev)
    local reloadable = { ["options.lua"] = true, ["keymaps.lua"] = true, ["autocmds.lua"] = true }
    local basename = vim.fn.fnamemodify(ev.file, ":t")
    if not reloadable[basename] then
      return
    end
    local ok, err = pcall(dofile, ev.file)
    if ok then
      vim.notify("Config recarregada: " .. basename, vim.log.levels.INFO)
    else
      vim.notify("Erro ao recarregar " .. basename .. ": " .. err, vim.log.levels.ERROR)
    end
  end,
})

-- Spell: habilitar apenas em filetypes de texto (nao em codigo)
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("spell_text", { clear = true }),
  pattern = { "markdown", "text", "gitcommit", "rst" },
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- Spell: VeryLazy já ocorre após VimEnter; agenda a verificação diretamente.
vim.schedule(function()
  local spell_dir = vim.fn.stdpath("data") .. "/site/spell"
  vim.fn.mkdir(spell_dir, "p")
  local pt_spl = spell_dir .. "/pt.utf-8.spl"
  if vim.fn.filereadable(pt_spl) == 0 then
    vim.notify("Baixando dicionário pt (português)...", vim.log.levels.INFO)
    local temporary = ("%s.%d.tmp"):format(pt_spl, vim.uv.os_getpid())
    local ok, err = pcall(vim.system, {
      "curl",
      "--connect-timeout",
      "10",
      "--max-time",
      "60",
      "-fLso",
      temporary,
      "https://ftp.nluug.nl/pub/vim/runtime/spell/pt.utf-8.spl",
    }, { text = true }, function(result)
      vim.schedule(function()
        if result.code == 0 then
          local renamed = vim.uv.fs_rename(temporary, pt_spl)
          if renamed then
            vim.notify("Dicionário pt instalado com sucesso!", vim.log.levels.INFO)
            return
          end
        end
        vim.uv.fs_unlink(temporary)
        vim.notify("Falha ao baixar dicionário. Rode :spell pt manualmente.", vim.log.levels.WARN)
      end)
    end)
    if not ok then
      vim.schedule(function()
        vim.notify("Não foi possível iniciar o download do dicionário: " .. tostring(err), vim.log.levels.WARN)
      end)
    end
  end
end)
