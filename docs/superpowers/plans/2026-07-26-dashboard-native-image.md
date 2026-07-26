# Dashboard Native Image Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Render the supplied PNG as a dashboard-only native image in WezTerm while preserving all normal Neovim workflows.

**Architecture:** Store the artwork in the configuration repository, add `3rd/image.nvim` with its Kitty backend, and isolate image creation/removal in the Alpha dashboard lifecycle. Alpha remains usable if image rendering cannot initialize.

**Tech Stack:** Neovim 0.12, lazy.nvim, Alpha.nvim, image.nvim, ImageMagick, WezTerm Kitty graphics protocol.

---

### Task 1: Add asset and renderer contract

**Files:**
- Create: `assets/dashboard.png`
- Modify: `tests/quiet_glass_spec.lua`

- [ ] **Step 1: Copy the user-approved asset**

```bash
mkdir -p assets
cp /Users/harshitsingh/Downloads/ascii-magic-1.png assets/dashboard.png
```

- [ ] **Step 2: Add failing asset contract**

Append to `tests/quiet_glass_spec.lua`:

```lua
local dashboard_image = vim.fn.stdpath("config") .. "/assets/dashboard.png"
assert(vim.uv.fs_stat(dashboard_image), "dashboard image asset must exist")
local image_ok = pcall(require, "image")
assert(image_ok, "image.nvim must be installed")
```

- [ ] **Step 3: Verify red state**

Run:

```bash
nvim --headless '+lua dofile("tests/quiet_glass_spec.lua")' '+qa'
```

Expected: failure containing `image.nvim must be installed`.

- [ ] **Step 4: Commit**

```bash
git add assets/dashboard.png tests/quiet_glass_spec.lua
git commit -m "test(nvim): define dashboard image contract"
```

### Task 2: Render and clear the dashboard image

**Files:**
- Create: `lua/config/dashboard_image.lua`
 - Create: `lua/plugins/dashboard-image.lua`
- Modify: `lua/plugins/dashboard.lua`
- Modify: `lazy-lock.json`

- [ ] **Step 1: Add failing lifecycle assertions**

Add assertions to the regression script:

```lua
assert(vim.g.dashboard_image_rendered == true, "dashboard image must render on Alpha startup")
assert(vim.g.dashboard_image_path == vim.fn.stdpath("config") .. "/assets/dashboard.png", "dashboard image must use repository asset")
```

- [ ] **Step 2: Verify red state**

Run the Task 1 command. Expected: failure containing `dashboard image must render on Alpha startup`.

- [ ] **Step 3: Add image.nvim spec**

Create `lua/plugins/dashboard-image.lua` with a lazy spec for `3rd/image.nvim`, `lazy = true`, `opts = { backend = "kitty", processor = "magick_cli", integrations = { markdown = { enabled = false }, neorg = { enabled = false } } }`.

Create `lua/config/dashboard_image.lua` with `render(bufnr)` and `clear()` functions. `render` must `pcall(require, "image")`, create exactly one image from `vim.fn.stdpath("config") .. "/assets/dashboard.png"` with `buffer = bufnr`, `window = vim.api.nvim_get_current_win()`, `with_virtual_padding = true`, and a fixed dashboard-sized geometry. It sets the two test globals only after `image:render()` succeeds. `clear` must call `image:clear()` through `pcall` and reset the globals. `dashboard.lua` must require this config module; a file under `lua/plugins/` is a lazy spec only, not a reusable module.

- [ ] **Step 5: Wire Alpha lifecycle**

Replace the ASCII header with blank padding in `dashboard.lua`. On Alpha startup, schedule `render(0)`. Create `BufWipeout` and `BufLeave` autocmds scoped to the Alpha buffer that call `clear()`. Keep all six existing action commands exactly unchanged.

- [ ] **Step 6: Install and verify green state**

Run:

```bash
nvim --headless '+Lazy! sync' '+qa'
nvim --headless '+lua dofile("tests/quiet_glass_spec.lua")' '+qa'
```

Expected: `QUIET_GLASS_SPEC_OK`.

- [ ] **Step 7: Commit**

```bash
git add lua/config/dashboard_image.lua lua/plugins/dashboard-image.lua lua/plugins/dashboard.lua lazy-lock.json tests/quiet_glass_spec.lua
git commit -m "feat(nvim): render dashboard native image"
```

### Task 3: Verify native rendering and normal paths

**Files:**
- Modify only if a verification failure identifies a specific defect.

- [ ] **Step 1: Verify actual WezTerm rendering**

Run `nvim` in WezTerm. Expected: one centered image above the action list, with the old ASCII header absent.

- [ ] **Step 2: Verify cleanup and bypasses**

Use each dashboard action, then run `nvim init.lua` and `printf '' | nvim`. Expected: image disappears after action; file and stdin startup never show it.

- [ ] **Step 3: Verify regression contract**

Run:

```bash
nvim --headless '+lua dofile("tests/quiet_glass_spec.lua")' '+qa'
```

Expected: `QUIET_GLASS_SPEC_OK`.

- [ ] **Step 4: Commit only verified corrections**

```bash
git add lua/plugins/dashboard-image.lua lua/plugins/dashboard.lua tests/quiet_glass_spec.lua lazy-lock.json
git commit -m "fix(nvim): preserve dashboard image lifecycle"
```
