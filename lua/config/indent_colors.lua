-- Indent guides discretas: as mesmas cores Diagnostic* que o snacks usa em
-- SnacksIndent1..8, misturadas ao fundo. O scope segue com a cor cheia.
local M = {}

local ALPHA = 0.3
local SOURCES = {
  "DiagnosticInfo",
  "DiagnosticHint",
  "DiagnosticWarn",
  "DiagnosticError",
  "DiagnosticInfo",
  "DiagnosticHint",
  "DiagnosticWarn",
  "DiagnosticError",
}

M.groups = {}
for i = 1, #SOURCES do
  M.groups[i] = "IndentGuideDim" .. i
end

-- Mistura canal a canal: alpha = 1 devolve fg, alpha = 0 devolve bg.
function M.blend(fg, bg, alpha)
  local result = 0
  for _, shift in ipairs({ 65536, 256, 1 }) do
    local f = math.floor(fg / shift) % 256
    local b = math.floor(bg / shift) % 256
    result = result + math.floor(b + (f - b) * alpha + 0.5) * shift
  end
  return result
end

-- Tema transparente não define o fundo do Normal.
local function background()
  local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  if bg then
    return bg
  end
  return vim.o.background == "light" and 0xffffff or 0x000000
end

function M.apply()
  local bg = background()
  for i, source in ipairs(SOURCES) do
    local fg = vim.api.nvim_get_hl(0, { name = source, link = false }).fg
    if fg then
      vim.api.nvim_set_hl(0, M.groups[i], { fg = M.blend(fg, bg, ALPHA), nocombine = true })
    else
      vim.api.nvim_set_hl(0, M.groups[i], { link = "SnacksIndent" })
    end
  end
end

function M.setup()
  M.apply()
  local group = vim.api.nvim_create_augroup("indent_colors", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.apply })
end

return M
