-- Cores das indent guides: versões discretas (misturadas ao fundo) das cores Diagnostic*.

local colors = require("config.indent_colors")

local function fg(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false }).fg
end

local function channels(c)
  return { math.floor(c / 65536) % 256, math.floor(c / 256) % 256, c % 256 }
end

describe("config/indent_colors", function()
  -- Mudar 'background' recarrega as cores padrão: definir os highlights depois dele.
  local function set_colors(normal)
    vim.api.nvim_set_hl(0, "Normal", normal)
    vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = 0x0000ff })
    vim.api.nvim_set_hl(0, "DiagnosticHint", { fg = 0x00ff00 })
    vim.api.nvim_set_hl(0, "DiagnosticWarn", { fg = 0xffff00 })
    vim.api.nvim_set_hl(0, "DiagnosticError", { fg = 0xff0000 })
  end

  before_each(function()
    vim.o.background = "dark"
    set_colors({ fg = 0xffffff, bg = 0x000000 })
  end)

  it("blend mistura fg e bg canal a canal", function()
    assert.equals(0xffffff, colors.blend(0xffffff, 0x000000, 1))
    assert.equals(0x000000, colors.blend(0xffffff, 0x000000, 0))
    assert.same({ 128, 0, 64 }, channels(colors.blend(0xff0080, 0x000000, 0.5)))
  end)

  it("define 8 grupos discretos, mais próximos do fundo que a cor original", function()
    colors.apply()
    assert.equals(8, #colors.groups)
    local dim_error = channels(fg("IndentGuideDim4"))
    assert.is_true(dim_error[1] > 0 and dim_error[1] < 255)
    assert.equals(0, dim_error[2])
    assert.are_not.equal(fg("IndentGuideDim1"), fg("IndentGuideDim2"))
  end)

  it("sem fundo definido (tema transparente) mistura com preto ou branco conforme o background", function()
    vim.o.background = "light"
    set_colors({ fg = 0x000000 })
    colors.apply()
    local dim_error = channels(fg("IndentGuideDim4"))
    assert.equals(255, dim_error[1])
    assert.is_true(dim_error[2] > 0 and dim_error[2] < 255)
  end)

  it("recalcula ao trocar de tema (ColorScheme)", function()
    colors.setup()
    vim.api.nvim_set_hl(0, "DiagnosticInfo", { fg = 0xffffff })
    vim.api.nvim_exec_autocmds("ColorScheme", {})
    local dim_info = channels(fg("IndentGuideDim1"))
    assert.is_true(dim_info[1] > 0)
  end)
end)
