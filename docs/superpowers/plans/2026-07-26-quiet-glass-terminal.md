# Quiet Glass Terminal Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a transparent Kanagawa Wave editor treatment and startup-only Alpha dashboard without changing existing editing workflows.

**Architecture:** Preserve the current plugin-per-file lazy.nvim structure. A new `dashboard.lua` owns Alpha configuration and reuses existing commands; Kanagawa owns transparent editor highlights; `ui.lua` refines only current lualine, bufferline, and indent-guide presentation. A headless Neovim integration script validates the observable contract.

**Tech Stack:** Neovim 0.12, lazy.nvim, Kanagawa, Alpha.nvim, Telescope, Neo-tree, Lazy.nvim, lualine, bufferline, Lua.

---

## File structure

| File | Responsibility |
| --- | --- |
| Create `lua/plugins/dashboard.lua` | Startup-only Alpha dashboard, its six actions, header, footer, and dashboard-specific highlights. |
| Modify `lua/plugins/colorscheme.lua` | Keep Kanagawa Wave and set transparent editor/dashboard backgrounds while leaving popup inputs and result lists readable. |
| Modify `lua/plugins/ui.lua` | Tune the existing lualine/bufferline/indent-guide contrast and exclude the Alpha buffer from indent guides. |
| Modify `lazy-lock.json` | Lock Alpha.nvim to the revision installed by Lazy. |
| Create `tests/quiet_glass_spec.lua` | Headless integration assertions for highlights, dashboard actions, and preserved mappings/commands. |

### Task 1: Add the failing integration contract

**Files:**
- Create: `tests/quiet_glass_spec.lua`

- [ ] **Step 1: Write the failing test**

Create the test script:

```lua
local function assert_equal(actual, expected, label)
  assert(actual == expected, string.format("%s: expected %s, got %s", label, vim.inspect(expected), vim.inspect(actual)))
end

local alpha_ok, alpha = pcall(require, "alpha")
assert(alpha_ok, "alpha.nvim must be installed")
assert(vim.bo.filetype == "alpha", "empty startup must open the Alpha dashboard")

local function highlight(name)
  return vim.api.nvim_get_hl(0, { name = name, link = false })
end

assert_equal(highlight("Normal").bg, nil, "Normal must be transparent")
assert_equal(highlight("NormalNC").bg, nil, "NormalNC must be transparent")
assert(highlight("NormalFloat").bg ~= nil, "NormalFloat must remain readable")
assert(vim.fn.maparg("<Space>ff", "n") ~= "", "project file search mapping must remain")
assert(vim.fn.maparg("<Space>fH", "n") ~= "", "home file search mapping must remain")
assert(vim.fn.maparg("<Space>e", "n") ~= "", "Neo-tree mapping must remain")
assert(vim.fn.exists(":Cheatsheet") == 2, "Cheatsheet command must remain")

local buttons = alpha.config.layout[2].val
assert_equal(#buttons, 6, "dashboard must expose six actions")
assert(vim.fn.has("nvim-0.12") == 1, "test requires Neovim 0.12")
print("QUIET_GLASS_SPEC_OK")
```

- [ ] **Step 2: Run the test and confirm it fails before Alpha is added**

Run:

```bash
nvim --headless "+lua dofile('tests/quiet_glass_spec.lua')" +qa
```

Expected: failure containing `alpha.nvim must be installed`.

- [ ] **Step 3: Commit the test contract**

```bash
git add tests/quiet_glass_spec.lua
git commit -m "test(nvim): define quiet glass contract"
```

### Task 2: Add the startup-only Alpha dashboard

**Files:**
- Create: `lua/plugins/dashboard.lua`
- Modify: `lazy-lock.json`

- [ ] **Step 1: Add Alpha with an empty-start event**

Create `lua/plugins/dashboard.lua`:

```lua
local function startup_footer()
  local version = vim.version()
  local date = os.date("%a, %d %b  %H:%M")
  return string.format("  NVIM v%d.%d.%d   %s", version.major, version.minor, version.patch, date)
end

return {
  {
    "goolord/alpha-nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      local alpha = require("alpha")
      local dashboard = require("alpha.themes.dashboard")

      dashboard.section.header.val = {
        "",
        "            quiet glass  ",
        "",
      }
      dashboard.section.buttons.val = {
        dashboard.button("f", "  Find file", "<cmd>Telescope find_files<cr>"),
        dashboard.button("r", "  Recent files", "<cmd>Telescope oldfiles<cr>"),
        dashboard.button("g", "  Search text", "<cmd>Telescope live_grep<cr>"),
        dashboard.button("e", "  Explorer", "<cmd>Neotree toggle<cr>"),
        dashboard.button("l", "  Plugin manager", "<cmd>Lazy<cr>"),
        dashboard.button("q", "  Quit", "<cmd>qa<cr>"),
      }
      dashboard.section.footer.val = startup_footer()
      dashboard.section.footer.opts.hl = "AlphaFooter"
      dashboard.section.header.opts.hl = "AlphaHeader"
      dashboard.section.buttons.opts.hl = "AlphaButtons"
      dashboard.opts.opts.noautocmd = true

      if vim.fn.argc() == 0 and vim.bo.filetype == "" then
        alpha.setup(dashboard.opts)
      end
    end,
  },
}
```

- [ ] **Step 2: Install and lock the new plugin**

Run:

```bash
nvim --headless "+Lazy! sync" +qa
```

Expected: Lazy installs `alpha-nvim` and updates `lazy-lock.json` with an `alpha-nvim` entry.

- [ ] **Step 3: Verify normal file startup bypasses the dashboard**

Run:

```bash
nvim --headless init.lua "+lua assert(vim.bo.filetype ~= 'alpha', 'dashboard opened for file startup'); print('FILE_STARTUP_OK')" +qa
```

Expected: `FILE_STARTUP_OK`.

- [ ] **Step 4: Commit the dashboard**

```bash
git add lua/plugins/dashboard.lua lazy-lock.json
git commit -m "feat(nvim): add startup dashboard"
```

### Task 3: Apply transparent Kanagawa editor surfaces

**Files:**
- Modify: `lua/plugins/colorscheme.lua`

- [ ] **Step 1: Extend the integration test with popup contrast checks**

Add these assertions after the existing `NormalFloat` assertion:

```lua
assert(highlight("Pmenu").bg ~= nil, "Pmenu must remain readable")
assert(highlight("TelescopeNormal").bg ~= nil, "Telescope results must remain readable")
assert(highlight("NeoTreeNormal").bg ~= nil, "Neo-tree must remain readable")
```

- [ ] **Step 2: Run the test and confirm it fails on the current theme setup**

Run:

```bash
nvim --headless "+lua dofile('tests/quiet_glass_spec.lua')" +qa
```

Expected: failure for `Normal must be transparent`.

- [ ] **Step 3: Update Kanagawa setup and targeted highlights**

Replace the `transparent` option with `true`, then add the following after `vim.cmd.colorscheme("kanagawa")` in the existing `config` function:

```lua
      local palette = require("kanagawa.colors").setup().palette
      local set_hl = vim.api.nvim_set_hl
      set_hl(0, "Normal", { bg = "NONE" })
      set_hl(0, "NormalNC", { bg = "NONE" })
      set_hl(0, "EndOfBuffer", { bg = "NONE" })
      set_hl(0, "SignColumn", { bg = "NONE" })
      set_hl(0, "LineNr", { bg = "NONE" })
      set_hl(0, "CursorLineNr", { bg = "NONE", fg = palette.springBlue, bold = true })
      set_hl(0, "AlphaHeader", { fg = palette.springBlue, bold = true })
      set_hl(0, "AlphaButtons", { fg = palette.fujiWhite })
      set_hl(0, "AlphaFooter", { fg = palette.fujiGray })
      set_hl(0, "NormalFloat", { bg = palette.sumiInk3 })
      set_hl(0, "FloatBorder", { fg = palette.springBlue, bg = palette.sumiInk3 })
      set_hl(0, "Pmenu", { bg = palette.sumiInk3 })
      set_hl(0, "TelescopeNormal", { bg = palette.sumiInk3 })
      set_hl(0, "NeoTreeNormal", { bg = palette.sumiInk3 })
```

- [ ] **Step 4: Run the integration test**

Run:

```bash
nvim --headless "+lua dofile('tests/quiet_glass_spec.lua')" +qa
```

Expected: `QUIET_GLASS_SPEC_OK`.

- [ ] **Step 5: Commit the visual treatment**

```bash
git add lua/plugins/colorscheme.lua tests/quiet_glass_spec.lua
git commit -m "feat(nvim): add transparent kanagawa surfaces"
```

### Task 4: Refine existing UI chrome without changing behavior

**Files:**
- Modify: `lua/plugins/ui.lua`

- [ ] **Step 1: Extend the test with existing chrome contract checks**

Add assertions before the final success print:

```lua
assert(vim.fn.maparg("<Space>bb", "n") ~= "", "alternate buffer mapping must remain")
assert(vim.fn.maparg("<Space>bd", "n") ~= "", "close buffer mapping must remain")
assert(vim.fn.maparg("<Space>bo", "n") ~= "", "close others mapping must remain")
```

- [ ] **Step 2: Update existing UI options only**

In `lualine` options, change component separators to an empty table and retain empty section separators:

```lua
component_separators = { left = "", right = "" },
section_separators = { left = "", right = "" },
```

In Bufferline’s `options` table, add:

```lua
separator_style = "thin",
hover = { enabled = true, delay = 150, reveal = { "close" } },
```

In the `ibl` exclusion list, append `"alpha"`:

```lua
filetypes = { "help", "neo-tree", "Trouble", "lazy", "mason", "notify", "checkhealth", "alpha" },
```

- [ ] **Step 3: Run the headless contract**

Run:

```bash
nvim --headless "+lua dofile('tests/quiet_glass_spec.lua')" +qa
```

Expected: `QUIET_GLASS_SPEC_OK`.

- [ ] **Step 4: Commit the UI refinement**

```bash
git add lua/plugins/ui.lua tests/quiet_glass_spec.lua
git commit -m "style(nvim): refine quiet glass chrome"
```

### Task 5: Exercise the end-to-end user paths

**Files:**
- Modify if needed: the smallest affected file from Tasks 2–4

- [ ] **Step 1: Verify dashboard startup in a real TTY**

Run:

```bash
nvim
```

Expected: a centered transparent Alpha dashboard with six action rows and a footer. Confirm the terminal wallpaper/desktop blurs behind the editor canvas while dashboard text remains readable.

- [ ] **Step 2: Exercise all dashboard actions**

In the dashboard, press `f`, `r`, `g`, `e`, `l`, and `q` in separate launches.

Expected: Telescope file picker, Telescope oldfiles, Telescope live grep, Neo-tree, Lazy, and clean Neovim exit respectively. No action adds a persistent dashboard bufferline entry.

- [ ] **Step 3: Verify direct startup and UI readability**

Run:

```bash
nvim init.lua
```

Expected: `init.lua` opens directly without a dashboard. Open Telescope, Blink completion, Neo-tree, and a floating diagnostic; each has a readable opaque background and rounded border.

- [ ] **Step 4: Run the complete automated check**

Run:

```bash
nvim --headless "+lua dofile('tests/quiet_glass_spec.lua')" +qa
```

Expected: `QUIET_GLASS_SPEC_OK` with no startup errors. The known unrelated treesitter `jsonc` warning may still appear.

- [ ] **Step 5: Commit any verification-driven correction**

```bash
git add lua/plugins/dashboard.lua lua/plugins/colorscheme.lua lua/plugins/ui.lua lazy-lock.json tests/quiet_glass_spec.lua
git commit -m "fix(nvim): preserve quiet glass integration"
```

Only create this commit when a verification step requires a correction.
