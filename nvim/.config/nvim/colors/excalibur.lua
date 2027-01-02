-- Excalibur dark colorscheme: Excalibur desktop chrome + Zed Insomnia syntax.
-- Keep surface/chrome hexes in sync with theme/.config/theme/dark/colors.css
-- and syntax hexes in sync with zed/.config/zed/themes/insomnia.json.

vim.cmd 'highlight clear'
if vim.fn.exists 'syntax_on' == 1 then vim.cmd 'syntax reset' end

vim.o.termguicolors = true
vim.o.background = 'dark'
vim.g.colors_name = 'excalibur'

local p = {
  -- excalibur chrome (dark/colors.css)
  crust = '#0B0C10',
  bg = '#0F1015',
  surface = '#15171D',
  cursorline = '#171922',
  overlay = '#20232B',
  overlay_hi = '#2A2E3A',
  visual = '#252A38',
  fg_chrome = '#A1BDCE',
  fg_strong = '#E8EDF0',
  muted = '#7A8494',
  dim = '#4A5060',
  accent = '#92C6F0',
  blue = '#81A0EA',
  ex_teal = '#A0E6DB',
  ex_purple = '#C6D0FF',
  ex_sand = '#F5DBC2',
  ex_green = '#B9E29D',
  ex_red = '#F07F87',

  -- insomnia syntax (zed/themes/insomnia.json)
  text = '#E8ECF9',
  punct = '#E0E2EA',
  comment = '#868EAD',
  keyword = '#FFCAFF',
  pink = '#F5C2E7',
  sky = '#9ED0F2',
  cyan = '#89DCEB',
  teal = '#94E2D5',
  sapphire = '#74C7EC',
  lavender = '#B4BEFE',
  green = '#BAEDC4',
  sand = '#E8DBBD',
  peach = '#FFC0B9',
  rose = '#EBA0AC',
  red = '#F38BA8',
  flamingo = '#F2CDCD',
  rosewater = '#F5E0DC',

  -- tinted surfaces blended against bg (#0F1015)
  search_bg = '#253A3B',
  lsp_ref_bg = '#222634',
  match_bg = '#2D2534',
  diff_add_bg = '#1A2721',
  diff_del_bg = '#291B23',
  diff_chg_bg = '#1A222D',
  diff_txt_bg = '#243448',
  diag_err_bg = '#24171E',
  diag_warn_bg = '#23201B',
  diag_info_bg = '#162326',
  diag_hint_bg = '#171C24',
}

local hl = function(group, opts) vim.api.nvim_set_hl(0, group, opts) end

-- editor ui
hl('Normal', { fg = p.text, bg = p.bg })
hl('NormalNC', { fg = p.text, bg = p.bg })
hl('NormalFloat', { fg = p.text, bg = p.surface })
hl('FloatBorder', { fg = p.overlay_hi, bg = p.surface })
hl('FloatTitle', { fg = p.accent, bg = p.surface, bold = true })
hl('FloatFooter', { fg = p.muted, bg = p.surface })

hl('Cursor', { fg = p.crust, bg = p.rosewater })
hl('lCursor', { link = 'Cursor' })
hl('CursorIM', { link = 'Cursor' })
hl('TermCursor', { fg = p.crust, bg = p.rosewater })
hl('CursorLine', { bg = p.cursorline })
hl('CursorColumn', { bg = p.cursorline })
hl('ColorColumn', { bg = p.surface })

hl('LineNr', { fg = p.muted })
hl('CursorLineNr', { fg = p.accent, bold = true })
hl('SignColumn', { fg = p.muted, bg = p.bg })
hl('FoldColumn', { fg = p.muted, bg = p.bg })
hl('Folded', { fg = p.fg_chrome, bg = p.surface })

hl('EndOfBuffer', { fg = p.bg })
hl('NonText', { fg = p.dim })
hl('Whitespace', { fg = p.dim })
hl('SpecialKey', { fg = p.dim })
hl('Conceal', { fg = p.muted })

hl('Visual', { bg = p.visual })
hl('VisualNOS', { bg = p.visual })
hl('Search', { fg = p.text, bg = p.search_bg })
hl('IncSearch', { fg = p.crust, bg = p.accent, bold = true })
hl('CurSearch', { fg = p.crust, bg = p.accent, bold = true })
hl('Substitute', { fg = p.crust, bg = p.peach, bold = true })
hl('MatchParen', { fg = p.keyword, bg = p.match_bg, bold = true })

hl('Pmenu', { fg = p.fg_chrome, bg = p.surface })
hl('PmenuSel', { fg = p.fg_strong, bg = p.overlay_hi, bold = true })
hl('PmenuKind', { fg = p.accent, bg = p.surface })
hl('PmenuKindSel', { fg = p.accent, bg = p.overlay_hi, bold = true })
hl('PmenuExtra', { fg = p.muted, bg = p.surface })
hl('PmenuExtraSel', { fg = p.fg_chrome, bg = p.overlay_hi })
hl('PmenuMatch', { fg = p.accent, bold = true })
hl('PmenuMatchSel', { fg = p.accent, bg = p.overlay_hi, bold = true })
hl('PmenuSbar', { bg = p.surface })
hl('PmenuThumb', { bg = p.overlay_hi })
hl('WildMenu', { link = 'PmenuSel' })

hl('StatusLine', { fg = p.fg_chrome, bg = p.crust })
hl('StatusLineNC', { fg = p.muted, bg = p.crust })
hl('WinBar', { fg = p.fg_chrome, bg = p.bg })
hl('WinBarNC', { fg = p.muted, bg = p.bg })
hl('TabLine', { fg = p.muted, bg = p.crust })
hl('TabLineFill', { bg = p.crust })
hl('TabLineSel', { fg = p.fg_strong, bg = p.surface, bold = true })
hl('WinSeparator', { fg = p.overlay })
hl('VertSplit', { link = 'WinSeparator' })

hl('Title', { fg = p.fg_strong, bold = true })
hl('Directory', { fg = p.accent })
hl('Question', { fg = p.accent })
hl('MoreMsg', { fg = p.accent })
hl('ModeMsg', { fg = p.fg_strong, bold = true })
hl('MsgArea', { fg = p.fg_chrome })
hl('ErrorMsg', { fg = p.red, bold = true })
hl('WarningMsg', { fg = p.sand, bold = true })
hl('QuickFixLine', { bg = p.overlay, bold = true })
hl('qfLineNr', { fg = p.accent })
hl('SnippetTabstop', { bg = p.overlay })
hl('ComplHint', { fg = p.muted, italic = true })
hl('ComplHintMore', { fg = p.accent, italic = true })

hl('SpellBad', { sp = p.red, undercurl = true })
hl('SpellCap', { sp = p.sand, undercurl = true })
hl('SpellLocal', { sp = p.teal, undercurl = true })
hl('SpellRare', { sp = p.lavender, undercurl = true })

hl('DiffAdd', { bg = p.diff_add_bg })
hl('DiffDelete', { bg = p.diff_del_bg })
hl('DiffChange', { bg = p.diff_chg_bg })
hl('DiffText', { bg = p.diff_txt_bg })
hl('Added', { fg = p.green })
hl('Changed', { fg = p.sand })
hl('Removed', { fg = p.red })

-- legacy vim syntax (fallback when treesitter is inactive)
hl('Comment', { fg = p.comment, italic = true })
hl('Constant', { fg = p.peach })
hl('String', { fg = p.green })
hl('Character', { fg = p.teal })
hl('Number', { fg = p.peach })
hl('Boolean', { fg = p.peach })
hl('Float', { fg = p.peach })

hl('Identifier', { fg = p.text })
hl('Function', { fg = p.sky })

hl('Statement', { fg = p.keyword })
hl('Conditional', { fg = p.keyword })
hl('Repeat', { fg = p.keyword })
hl('Label', { fg = p.sapphire })
hl('Operator', { fg = p.cyan })
hl('Keyword', { fg = p.keyword })
hl('Exception', { fg = p.keyword })

hl('PreProc', { fg = p.pink })
hl('Include', { fg = p.keyword })
hl('Define', { fg = p.pink })
hl('Macro', { fg = p.teal })
hl('PreCondit', { fg = p.pink })

hl('Type', { fg = p.sand })
hl('StorageClass', { fg = p.keyword })
hl('Structure', { fg = p.sand })
hl('Typedef', { fg = p.sand })

hl('Special', { fg = p.pink })
hl('SpecialChar', { fg = p.pink })
hl('Tag', { fg = p.sky })
hl('Delimiter', { fg = p.punct })
hl('SpecialComment', { fg = p.comment, italic = true })
hl('Debug', { fg = p.peach })

hl('Underlined', { fg = p.sky, underline = true })
hl('Error', { fg = p.red })
hl('Todo', { fg = p.crust, bg = p.flamingo, bold = true })

-- treesitter captures (insomnia.json mapping)
hl('@variable', { fg = p.text })
hl('@variable.builtin', { fg = p.red })
hl('@variable.parameter', { fg = p.rose })
hl('@variable.parameter.builtin', { fg = p.red, italic = true })
hl('@variable.member', { fg = p.sky })

hl('@constant', { fg = p.peach })
hl('@constant.builtin', { fg = p.peach })
hl('@constant.macro', { fg = p.keyword })

hl('@module', { fg = p.sand, italic = true })
hl('@module.builtin', { fg = p.sand, italic = true })
hl('@label', { fg = p.sapphire })

hl('@string', { fg = p.green })
hl('@string.documentation', { fg = p.teal, italic = true })
hl('@string.regexp', { fg = p.peach })
hl('@string.escape', { fg = p.pink })
hl('@string.special', { fg = p.pink })
hl('@string.special.symbol', { fg = p.flamingo })
hl('@string.special.path', { fg = p.pink })
hl('@string.special.url', { fg = p.rosewater, italic = true, underline = true })

hl('@character', { fg = p.teal })
hl('@character.special', { fg = p.pink })

hl('@boolean', { fg = p.peach })
hl('@number', { fg = p.peach })
hl('@number.float', { fg = p.peach })

hl('@type', { fg = p.sand })
hl('@type.builtin', { fg = p.keyword, italic = true })
hl('@type.definition', { fg = p.sand })

hl('@attribute', { fg = p.peach })
hl('@attribute.builtin', { fg = p.peach })
hl('@property', { fg = p.sky })

hl('@function', { fg = p.sky })
hl('@function.builtin', { fg = p.peach })
hl('@function.call', { fg = p.sky })
hl('@function.macro', { fg = p.teal })
hl('@function.method', { fg = p.sky })
hl('@function.method.call', { fg = p.sky })

hl('@constructor', { fg = p.flamingo })
hl('@operator', { fg = p.cyan })

hl('@keyword', { fg = p.keyword })
hl('@keyword.coroutine', { fg = p.keyword })
hl('@keyword.function', { fg = p.keyword })
hl('@keyword.operator', { fg = p.keyword })
hl('@keyword.import', { fg = p.keyword })
hl('@keyword.type', { fg = p.keyword })
hl('@keyword.modifier', { fg = p.keyword })
hl('@keyword.repeat', { fg = p.keyword })
hl('@keyword.return', { fg = p.keyword })
hl('@keyword.debug', { fg = p.keyword })
hl('@keyword.exception', { fg = p.keyword })
hl('@keyword.conditional', { fg = p.keyword })
hl('@keyword.conditional.ternary', { fg = p.keyword })
hl('@keyword.directive', { fg = p.pink })
hl('@keyword.directive.define', { fg = p.pink })
hl('@keyword.export', { fg = p.cyan })

hl('@punctuation', { fg = p.punct })
hl('@punctuation.delimiter', { fg = p.punct })
hl('@punctuation.bracket', { fg = p.punct })
hl('@punctuation.special', { fg = p.pink })

hl('@comment', { fg = p.comment, italic = true })
hl('@comment.documentation', { fg = p.comment, italic = true })
hl('@comment.error', { fg = p.red, italic = true })
hl('@comment.warning', { fg = p.sand, italic = true })
hl('@comment.todo', { fg = p.flamingo, italic = true })
hl('@comment.note', { fg = p.rosewater, italic = true })

hl('@markup.strong', { fg = p.rose, bold = true })
hl('@markup.italic', { fg = p.rose, italic = true })
hl('@markup.strikethrough', { fg = p.muted, strikethrough = true })
hl('@markup.underline', { underline = true })
hl('@markup.heading', { fg = p.fg_strong, bold = true })
hl('@markup.heading.1', { fg = p.accent, bold = true })
hl('@markup.heading.2', { fg = p.sky, bold = true })
hl('@markup.heading.3', { fg = p.teal, bold = true })
hl('@markup.heading.4', { fg = p.sand, bold = true })
hl('@markup.heading.5', { fg = p.lavender, bold = true })
hl('@markup.heading.6', { fg = p.rose, bold = true })
hl('@markup.quote', { fg = p.fg_chrome, italic = true })
hl('@markup.math', { fg = p.peach })
hl('@markup.link', { fg = p.lavender })
hl('@markup.link.label', { fg = p.lavender })
hl('@markup.link.url', { fg = p.sky, italic = true, underline = true })
hl('@markup.raw', { fg = p.green })
hl('@markup.raw.block', { fg = p.green })
hl('@markup.list', { fg = p.teal })
hl('@markup.list.checked', { fg = p.green })
hl('@markup.list.unchecked', { fg = p.muted })

hl('@diff.plus', { fg = p.green })
hl('@diff.minus', { fg = p.red })
hl('@diff.delta', { fg = p.sand })

hl('@tag', { fg = p.sky })
hl('@tag.builtin', { fg = p.sky })
hl('@tag.attribute', { fg = p.sand, italic = true })
hl('@tag.delimiter', { fg = p.teal })

-- lsp semantic tokens
hl('@lsp.type.class', { link = '@type' })
hl('@lsp.type.comment', { link = '@comment' })
hl('@lsp.type.decorator', { link = '@attribute' })
hl('@lsp.type.enum', { fg = p.teal, bold = true })
hl('@lsp.type.enumMember', { link = '@constant' })
hl('@lsp.type.function', { link = '@function' })
hl('@lsp.type.interface', { fg = p.sand, italic = true })
hl('@lsp.type.keyword', { link = '@keyword' })
hl('@lsp.type.macro', { link = '@function.macro' })
hl('@lsp.type.method', { link = '@function.method' })
hl('@lsp.type.namespace', { link = '@module' })
hl('@lsp.type.number', { link = '@number' })
hl('@lsp.type.operator', { link = '@operator' })
hl('@lsp.type.parameter', { link = '@variable.parameter' })
hl('@lsp.type.property', { link = '@property' })
hl('@lsp.type.regexp', { link = '@string.regexp' })
hl('@lsp.type.string', { link = '@string' })
hl('@lsp.type.struct', { link = '@type' })
hl('@lsp.type.type', { link = '@type' })
hl('@lsp.type.typeParameter', { fg = p.sand, italic = true })
hl('@lsp.type.variable', {}) -- defer to treesitter so builtins/params keep their colors
hl('@lsp.typemod.function.defaultLibrary', { link = '@function.builtin' })
hl('@lsp.typemod.variable.defaultLibrary', { link = '@variable.builtin' })
hl('@lsp.typemod.variable.readonly', { link = '@constant' })

-- diagnostics & lsp ui
hl('DiagnosticError', { fg = p.red })
hl('DiagnosticWarn', { fg = p.sand })
hl('DiagnosticInfo', { fg = p.teal })
hl('DiagnosticHint', { fg = p.muted })
hl('DiagnosticOk', { fg = p.green })

hl('DiagnosticVirtualTextError', { fg = p.red, bg = p.diag_err_bg })
hl('DiagnosticVirtualTextWarn', { fg = p.sand, bg = p.diag_warn_bg })
hl('DiagnosticVirtualTextInfo', { fg = p.teal, bg = p.diag_info_bg })
hl('DiagnosticVirtualTextHint', { fg = p.muted, bg = p.diag_hint_bg })
hl('DiagnosticVirtualTextOk', { fg = p.green, bg = p.diff_add_bg })

hl('DiagnosticUnderlineError', { sp = p.red, undercurl = true })
hl('DiagnosticUnderlineWarn', { sp = p.sand, undercurl = true })
hl('DiagnosticUnderlineInfo', { sp = p.teal, undercurl = true })
hl('DiagnosticUnderlineHint', { sp = p.muted, undercurl = true })
hl('DiagnosticUnderlineOk', { sp = p.green, undercurl = true })

hl('DiagnosticFloatingError', { fg = p.red })
hl('DiagnosticFloatingWarn', { fg = p.sand })
hl('DiagnosticFloatingInfo', { fg = p.teal })
hl('DiagnosticFloatingHint', { fg = p.fg_chrome })
hl('DiagnosticSignError', { fg = p.red })
hl('DiagnosticSignWarn', { fg = p.sand })
hl('DiagnosticSignInfo', { fg = p.teal })
hl('DiagnosticSignHint', { fg = p.muted })
hl('DiagnosticUnnecessary', { fg = p.muted })
hl('DiagnosticDeprecated', { fg = p.muted, strikethrough = true })

hl('LspReferenceText', { bg = p.lsp_ref_bg })
hl('LspReferenceRead', { bg = p.lsp_ref_bg })
hl('LspReferenceWrite', { bg = p.lsp_ref_bg, underline = true })
hl('LspSignatureActiveParameter', { fg = p.accent, bg = p.overlay, bold = true })
hl('LspInlayHint', { fg = p.muted, italic = true })
hl('LspCodeLens', { fg = p.muted, italic = true })

-- gitsigns
hl('GitSignsAdd', { fg = p.green })
hl('GitSignsChange', { fg = p.sand })
hl('GitSignsDelete', { fg = p.red })
hl('GitSignsCurrentLineBlame', { fg = p.muted, italic = true })
hl('GitSignsAddInline', { bg = p.diff_add_bg })
hl('GitSignsChangeInline', { bg = p.diff_chg_bg })
hl('GitSignsDeleteInline', { bg = p.diff_del_bg })

-- telescope
hl('TelescopeNormal', { fg = p.fg_chrome, bg = p.surface })
hl('TelescopeBorder', { fg = p.overlay_hi, bg = p.surface })
hl('TelescopeTitle', { fg = p.accent, bg = p.surface, bold = true })
hl('TelescopePromptNormal', { fg = p.text, bg = p.surface })
hl('TelescopePromptBorder', { fg = p.overlay_hi, bg = p.surface })
hl('TelescopePromptTitle', { fg = p.crust, bg = p.accent, bold = true })
hl('TelescopePromptPrefix', { fg = p.accent, bg = p.surface })
hl('TelescopePromptCounter', { fg = p.muted, bg = p.surface })
hl('TelescopeResultsNormal', { fg = p.fg_chrome, bg = p.surface })
hl('TelescopeResultsBorder', { fg = p.overlay_hi, bg = p.surface })
hl('TelescopeResultsTitle', { fg = p.fg_strong, bg = p.surface })
hl('TelescopePreviewNormal', { fg = p.text, bg = p.crust })
hl('TelescopePreviewBorder', { fg = p.overlay_hi, bg = p.crust })
hl('TelescopePreviewTitle', { fg = p.fg_strong, bg = p.crust, bold = true })
hl('TelescopeSelection', { fg = p.fg_strong, bg = p.overlay_hi, bold = true })
hl('TelescopeSelectionCaret', { fg = p.accent, bg = p.overlay_hi })
hl('TelescopeMatching', { fg = p.accent, bold = true })

-- which-key
hl('WhichKey', { fg = p.accent, bold = true })
hl('WhichKeyNormal', { fg = p.fg_chrome, bg = p.surface })
hl('WhichKeyBorder', { fg = p.overlay_hi, bg = p.surface })
hl('WhichKeyTitle', { fg = p.accent, bg = p.surface, bold = true })
hl('WhichKeyGroup', { fg = p.keyword })
hl('WhichKeyDesc', { fg = p.text })
hl('WhichKeySeparator', { fg = p.muted })
hl('WhichKeyValue', { fg = p.muted })

-- mini.statusline & mini.icons
hl('MiniStatuslineModeNormal', { fg = p.crust, bg = p.accent, bold = true })
hl('MiniStatuslineModeInsert', { fg = p.crust, bg = p.ex_green, bold = true })
hl('MiniStatuslineModeVisual', { fg = p.crust, bg = p.blue, bold = true })
hl('MiniStatuslineModeReplace', { fg = p.crust, bg = p.ex_red, bold = true })
hl('MiniStatuslineModeCommand', { fg = p.crust, bg = p.ex_sand, bold = true })
hl('MiniStatuslineModeOther', { fg = p.crust, bg = p.ex_teal, bold = true })
hl('MiniStatuslineDevinfo', { fg = p.fg_chrome, bg = p.surface })
hl('MiniStatuslineFilename', { fg = p.fg_strong, bg = p.crust })
hl('MiniStatuslineFileinfo', { fg = p.fg_chrome, bg = p.surface })
hl('MiniStatuslineInactive', { fg = p.muted, bg = p.crust })

hl('MiniIconsAzure', { fg = p.sapphire })
hl('MiniIconsBlue', { fg = p.accent })
hl('MiniIconsCyan', { fg = p.teal })
hl('MiniIconsGreen', { fg = p.green })
hl('MiniIconsGrey', { fg = p.muted })
hl('MiniIconsOrange', { fg = p.peach })
hl('MiniIconsPurple', { fg = p.keyword })
hl('MiniIconsRed', { fg = p.red })
hl('MiniIconsYellow', { fg = p.sand })

-- blink.cmp
hl('BlinkCmpMenu', { fg = p.fg_chrome, bg = p.surface })
hl('BlinkCmpMenuBorder', { fg = p.overlay_hi, bg = p.surface })
hl('BlinkCmpMenuSelection', { fg = p.fg_strong, bg = p.overlay_hi, bold = true })
hl('BlinkCmpScrollBarThumb', { bg = p.overlay_hi })
hl('BlinkCmpScrollBarGutter', { bg = p.surface })
hl('BlinkCmpLabel', { fg = p.text })
hl('BlinkCmpLabelDeprecated', { fg = p.muted, strikethrough = true })
hl('BlinkCmpLabelMatch', { fg = p.accent, bold = true })
hl('BlinkCmpLabelDetail', { fg = p.muted })
hl('BlinkCmpLabelDescription', { fg = p.muted })
hl('BlinkCmpSource', { fg = p.muted })
hl('BlinkCmpGhostText', { fg = p.muted, italic = true })
hl('BlinkCmpDoc', { fg = p.text, bg = p.surface })
hl('BlinkCmpDocBorder', { fg = p.overlay_hi, bg = p.surface })
hl('BlinkCmpDocSeparator', { fg = p.overlay, bg = p.surface })
hl('BlinkCmpSignatureHelp', { fg = p.text, bg = p.surface })
hl('BlinkCmpSignatureHelpBorder', { fg = p.overlay_hi, bg = p.surface })
hl('BlinkCmpSignatureHelpActiveParameter', { fg = p.accent, bold = true })

hl('BlinkCmpKind', { fg = p.accent })
hl('BlinkCmpKindText', { fg = p.fg_chrome })
hl('BlinkCmpKindMethod', { fg = p.sky })
hl('BlinkCmpKindFunction', { fg = p.sky })
hl('BlinkCmpKindConstructor', { fg = p.flamingo })
hl('BlinkCmpKindField', { fg = p.sky })
hl('BlinkCmpKindVariable', { fg = p.text })
hl('BlinkCmpKindClass', { fg = p.sand })
hl('BlinkCmpKindInterface', { fg = p.sand })
hl('BlinkCmpKindModule', { fg = p.sand })
hl('BlinkCmpKindProperty', { fg = p.sky })
hl('BlinkCmpKindUnit', { fg = p.peach })
hl('BlinkCmpKindValue', { fg = p.peach })
hl('BlinkCmpKindEnum', { fg = p.teal })
hl('BlinkCmpKindKeyword', { fg = p.keyword })
hl('BlinkCmpKindSnippet', { fg = p.pink })
hl('BlinkCmpKindColor', { fg = p.rose })
hl('BlinkCmpKindFile', { fg = p.accent })
hl('BlinkCmpKindReference', { fg = p.lavender })
hl('BlinkCmpKindFolder', { fg = p.accent })
hl('BlinkCmpKindEnumMember', { fg = p.peach })
hl('BlinkCmpKindConstant', { fg = p.peach })
hl('BlinkCmpKindStruct', { fg = p.sand })
hl('BlinkCmpKindEvent', { fg = p.peach })
hl('BlinkCmpKindOperator', { fg = p.cyan })
hl('BlinkCmpKindTypeParameter', { fg = p.sand })

-- fidget, mason, optional kickstart plugins (indent_line, neo-tree)
hl('FidgetTitle', { fg = p.accent, bold = true })
hl('FidgetTask', { fg = p.muted })

hl('MasonNormal', { fg = p.text, bg = p.surface })
hl('MasonHeader', { fg = p.crust, bg = p.accent, bold = true })
hl('MasonHighlight', { fg = p.accent })
hl('MasonHighlightBlock', { fg = p.crust, bg = p.accent })
hl('MasonHighlightBlockBold', { fg = p.crust, bg = p.accent, bold = true })
hl('MasonMuted', { fg = p.muted })
hl('MasonMutedBlock', { fg = p.fg_chrome, bg = p.overlay })

hl('IblIndent', { fg = p.overlay })
hl('IblScope', { fg = p.muted })

hl('NeoTreeNormal', { fg = p.fg_chrome, bg = p.crust })
hl('NeoTreeNormalNC', { fg = p.fg_chrome, bg = p.crust })
hl('NeoTreeDirectoryName', { fg = p.fg_strong })
hl('NeoTreeDirectoryIcon', { fg = p.accent })
hl('NeoTreeRootName', { fg = p.accent, bold = true })
hl('NeoTreeIndentMarker', { fg = p.overlay })
hl('NeoTreeGitAdded', { fg = p.green })
hl('NeoTreeGitModified', { fg = p.sand })
hl('NeoTreeGitDeleted', { fg = p.red })
hl('NeoTreeGitUntracked', { fg = p.teal })

-- embedded :terminal ansi palette (matches ghostty's nvimdark-excalibur)
vim.g.terminal_color_0 = p.crust
vim.g.terminal_color_1 = p.peach
vim.g.terminal_color_2 = p.green
vim.g.terminal_color_3 = p.sand
vim.g.terminal_color_4 = p.sky
vim.g.terminal_color_5 = p.keyword
vim.g.terminal_color_6 = p.teal
vim.g.terminal_color_7 = p.text
vim.g.terminal_color_8 = p.muted
vim.g.terminal_color_9 = p.red
vim.g.terminal_color_10 = p.green
vim.g.terminal_color_11 = p.sand
vim.g.terminal_color_12 = p.accent
vim.g.terminal_color_13 = p.pink
vim.g.terminal_color_14 = p.cyan
vim.g.terminal_color_15 = p.fg_strong
