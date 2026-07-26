# Quiet Glass Terminal Design

**Status:** approved for implementation planning

## Goal

Create a showpiece Neovim presentation that keeps the current Kanagawa Wave identity, exposes the existing WezTerm backdrop blur through transparent editor surfaces, and displays a restrained dashboard only when Neovim starts without a file or stdin.

## Existing foundation

- Theme: `rebelot/kanagawa.nvim`, Wave variant.
- WezTerm already supplies the terminal effect:
  - `window_background_opacity = 0.94`
  - `macos_window_background_blur = 24`
- Existing UI integrations remain authoritative: Telescope, Neo-tree, Lazy, lualine, bufferline, which-key, and Blink completion.

## Scope

### Transparent visual treatment

- Preserve Kanagawa Wave as the sole colorscheme.
- Make the editor canvas and dashboard transparent so WezTerm renders the backdrop blur.
- Keep input/result/list surfaces readable: completion, Telescope, Neo-tree, notifications, and floating diagnostics retain explicit opaque or translucent backgrounds.
- Standardize floating UI on rounded borders and a quiet Kanagawa slate-blue focus accent.
- Reduce inactive lualine and bufferline contrast while preserving a clearly identifiable active buffer and status.
- Do not add gradients, glass-card styling, looping animation, novelty panels, or fake telemetry.

### Startup-only dashboard

Use `goolord/alpha-nvim` with its `dashboard` theme.

- Load the dashboard only when Neovim starts without a file or stdin.
- Use a centered, neutral Neovim/monogram-style ASCII header. Do not copy the Arabic mark in the reference image.
- Present exactly six actions, each with an icon and key hint:
  1. Find file
  2. Recent files
  3. Search text
  4. Explorer
  5. Plugin manager
  6. Quit
- Include a quiet footer with Neovim version, available plugin-load/startup timing, and date/time when the data is available.
- Opening a file replaces the dashboard normally; it does not become a persistent bufferline tab.
- Do not add animations.

### Integration contract

Dashboard actions must reuse current integrations rather than introducing alternate paths:

| Action | Existing integration |
| --- | --- |
| Find file | Telescope `find_files` |
| Recent files | Telescope `oldfiles` |
| Search text | Telescope `live_grep` |
| Explorer | Neo-tree |
| Plugin manager | Lazy |
| Quit | `:qa` |

## Configuration boundaries

- `lua/plugins/dashboard.lua`: Alpha setup, header, actions, footer, and startup-only behavior.
- `lua/plugins/colorscheme.lua`: Kanagawa transparent setup and targeted highlight overrides.
- `lua/plugins/ui.lua`: existing lualine, bufferline, and indent-guide visual refinements only.
- `lua/config/autocmds.lua`: only if Alpha needs a targeted cleanup hook when an action opens a real buffer.

No global keymap changes. No WezTerm changes in the initial pass. No replacement of existing plugins or workflows.

## Failure boundaries

- Alpha must be lazy-loaded for empty startup.
- If Alpha fails to load, Neovim must still start normally.
- Visual regressions are corrected at the affected highlight group; transparency is not applied indiscriminately to interactive lists or inputs.
- The dashboard does not change normal file, project, search, explorer, LSP, completion, buffer, or tab workflows.

## Verification

### Automated smoke checks

1. `nvim --headless` starts without errors.
2. Existing Telescope home/project searches, cheatsheet, Neo-tree, and buffer-control mappings still exist.
3. Alpha’s six actions resolve to the established commands/functions.
4. Transparent editor groups apply while popup/list groups retain readable backgrounds.
5. `:Cheatsheet` and its completion continue working.

### Interactive checks

1. Run `nvim` with no argument: the centered transparent dashboard appears over WezTerm blur.
2. Exercise every dashboard action once.
3. Run `nvim <file>`: the target file opens directly without the dashboard.
4. Open Telescope, completion, Neo-tree, and diagnostics: each remains readable and rounded.
5. Open multiple buffers and splits: bufferline and the global lualine continue working.

## Non-goals

- Changing the WezTerm blur/opacity values.
- Replacing Kanagawa Wave.
- Replacing Telescope, Neo-tree, Lazy, lualine, bufferline, or Blink.
- Adding a full-screen terminal dashboard, an animation system, or a custom status framework.
