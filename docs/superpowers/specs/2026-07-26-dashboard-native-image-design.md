# Dashboard Native Image Design

**Status:** approved for implementation planning

## Goal

Replace the Alpha dashboard's current ASCII logo and `quiet glass · Neovim` text with the supplied artwork rendered as a native terminal image in WezTerm.

## Asset

- Source: `/Users/harshitsingh/Downloads/ascii-magic-1.png`
- Repository destination: `assets/dashboard.png`
- The configuration must render the repository copy, never the Downloads path.

## Rendering

- Add `3rd/image.nvim` as the sole image rendering dependency.
- Configure its backend for the terminal-native image protocol supported by WezTerm.
- Render the PNG only when the startup-only Alpha dashboard is active.
- The dashboard image must be centered horizontally and positioned above the six existing action buttons.
- Increase dashboard top/bottom padding so image, action list, and footer form one vertically centered composition.
- The image replaces the ASCII header completely; do not retain a second textual logo or `quiet glass · Neovim` subtitle.

## Lifecycle

- Create the image only after Alpha opens its dashboard buffer.
- Clear the image when the Alpha buffer is replaced, wiped, or when an action opens another buffer.
- Do not render images in normal file buffers, Telescope, Neo-tree, completion, diagnostics, or other floating UI.
- Normal `nvim <file>` startup remains image-free, as does all stdin startup.

## Integration boundaries

- Preserve the six existing dashboard actions and their exact commands.
- Preserve Kanagawa transparency, opaque interactive surfaces, lualine, bufferline, and existing mappings.
- Do not change WezTerm opacity, blur, fonts, or terminal configuration.
- No animation is included in this scope.

## Failure behavior

- If the image renderer cannot initialize, Alpha still opens with the action list and footer; startup must not error.
- If the asset is absent, report a concise notification only when the dashboard is opened; do not affect file startup.

## Verification

1. `nvim --headless` starts without errors and existing regression checks pass.
2. `nvim` with no file opens Alpha, renders one native image, and retains six dashboard actions.
3. Each action clears the image and opens its established integration.
4. `nvim init.lua` and redirected stdin do not create an Alpha image.
5. Telescope, Neo-tree, completion, diagnostics, buffers, and splits remain image-free and readable.
6. Confirm the composition visually in WezTerm at the user's usual terminal size.

## Non-goals

- ASCII conversion or animation.
- Replacing Alpha, Kanagawa, or the existing dashboard actions.
- Rendering images outside the dashboard.
