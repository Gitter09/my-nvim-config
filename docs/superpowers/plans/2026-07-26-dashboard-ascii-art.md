# Dashboard ASCII Art Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the native PNG dashboard with centered, colored, terminal-safe Unicode/Braille artwork.

**Architecture:** Remove all image renderer code and restore Alpha to a self-contained text layout. The dashboard owns a compact curated art block and assigns three Kanagawa highlight groups to visual bands; existing actions and startup guard remain unchanged.

**Tech Stack:** Neovim 0.12, lazy.nvim, Alpha.nvim, Kanagawa Wave, Lua.

---

### Task 1: Define the ASCII clean-cutover contract

**Files:**
- Modify: `tests/quiet_glass_spec.lua`

- [ ] **Step 1: Write failing removal and art assertions**

Replace image-renderer assertions with:

```lua
assert(not vim.uv.fs_stat(vim.fn.stdpath("config") .. "/assets/dashboard.png"), "dashboard PNG must be removed")
assert(not pcall(require, "image"), "image.nvim must be removed")
assert(vim.fn.hlexists("AlphaArtOuter") == 1, "outer artwork highlight must exist")
assert(vim.fn.hlexists("AlphaArtCore") == 1, "core artwork highlight must exist")
assert(vim.fn.hlexists("AlphaArtRing") == 1, "ring artwork highlight must exist")
```

- [ ] **Step 2: Run red test**

```bash
nvim --headless '+lua dofile("tests/quiet_glass_spec.lua")' '+qa'
```

Expected: failure containing `dashboard PNG must be removed`.

- [ ] **Step 3: Commit contract**

```bash
git add tests/quiet_glass_spec.lua
git commit -m "test(nvim): define dashboard ascii contract"
```

### Task 2: Remove native image rendering

**Files:**
- Delete: `assets/dashboard.png`
- Delete: `lua/config/dashboard_image.lua`
- Delete: `lua/plugins/dashboard-image.lua`
- Modify: `lua/plugins/dashboard.lua`
- Modify: `lazy-lock.json`

- [ ] **Step 1: Remove renderer references**

Delete the two image Lua files and PNG. Remove `require("config.dashboard_image")`, Alpha image setup calls, and image padding from `dashboard.lua`. Remove only the `image.nvim` lockfile entry, preserving unrelated lockfile modifications.

- [ ] **Step 2: Run red test**

Run the Task 1 command. Expected: failure containing `outer artwork highlight must exist`.

- [ ] **Step 3: Commit removal**

```bash
git add -u assets lua/config/dashboard_image.lua lua/plugins/dashboard-image.lua lua/plugins/dashboard.lua lazy-lock.json
git commit -m "refactor(nvim): remove dashboard image renderer"
```

### Task 3: Render colored Braille artwork

**Files:**
- Modify: `lua/plugins/dashboard.lua`
- Modify: `lua/plugins/colorscheme.lua`
- Modify: `tests/quiet_glass_spec.lua`

- [ ] **Step 1: Add failing dimensional assertions**

Add assertions that the Alpha layout contains a text group with 18–22 lines, no line wider than 68 display columns, and six buttons.

- [ ] **Step 2: Add three Kanagawa artwork groups**

After applying Kanagawa, create `AlphaArtOuter`, `AlphaArtCore`, and `AlphaArtRing` with slate-blue, fujiWhite, and copper/orange foregrounds respectively.

- [ ] **Step 3: Add compact text layout**

Replace the dashboard header with a curated 18–22 line Braille block derived from the supplied art. Use Alpha text groups to apply Outer/Core/Ring highlights to visual bands. Add 2–3 rows padding before the unchanged action list and retain the existing footer.

- [ ] **Step 4: Run green test**

```bash
nvim --headless '+lua dofile("tests/quiet_glass_spec.lua")' '+qa'
```

Expected: `QUIET_GLASS_SPEC_OK`.

- [ ] **Step 5: Commit art implementation**

```bash
git add lua/plugins/dashboard.lua lua/plugins/colorscheme.lua tests/quiet_glass_spec.lua
git commit -m "feat(nvim): add colored dashboard ascii art"
```

### Task 4: Verify startup and terminal presentation

**Files:**
- Modify only if a concrete verification failure requires it.

- [ ] **Step 1: Verify startup modes**

```bash
nvim --headless '+lua dofile("tests/quiet_glass_spec.lua")' '+qa'
nvim --headless init.lua '+lua assert(vim.bo.filetype ~= "alpha"); print("FILE_STARTUP_OK")' '+qa'
printf '' | nvim --headless '+lua assert(vim.bo.filetype ~= "alpha"); print("STDIN_STARTUP_OK")' '+qa'
```

Expected: `QUIET_GLASS_SPEC_OK`, `FILE_STARTUP_OK`, and `STDIN_STARTUP_OK`.

- [ ] **Step 2: Verify in WezTerm**

Run `nvim` in the user's normal WezTerm window. Expected: centered art with visible three-band Kanagawa aurora color, no horizontal clipping, six actions, and footer.

- [ ] **Step 3: Commit verified correction only**

```bash
git add lua/plugins/dashboard.lua lua/plugins/colorscheme.lua tests/quiet_glass_spec.lua lazy-lock.json
git commit -m "fix(nvim): balance dashboard ascii layout"
```
