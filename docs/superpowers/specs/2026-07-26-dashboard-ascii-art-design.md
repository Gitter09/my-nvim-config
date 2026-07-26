# Dashboard ASCII Art Design

**Status:** approved for implementation planning

## Goal

Replace the unsuccessful native PNG dashboard rendering with a static, terminal-safe Unicode/Braille artwork derived from the user's supplied art.

## Clean cutover

Remove every native-image concern:

- `assets/dashboard.png`
- `lua/config/dashboard_image.lua`
- `lua/plugins/dashboard-image.lua`
- `3rd/image.nvim` from `lazy-lock.json`
- image-specific dashboard lifecycle calls
- image-specific regression assertions

No terminal image protocol, ImageMagick integration, or raster asset remains in the configuration.

## Artwork and layout

- Store a curated, terminal-safe center crop of the supplied Braille artwork in the Alpha dashboard configuration.
- Keep the block within 68 columns and 18–22 rows to avoid clipping in an ordinary WezTerm window.
- Replace the old `quiet glass` ASCII wordmark and the PNG completely.
- Center the artwork above the existing six action rows with 2–3 blank rows of separation.
- Keep the action list and footer centered beneath it as one vertically balanced composition.

## Kanagawa aurora coloring

Render the artwork through Alpha/Neovim highlight segments, never ANSI escape sequences:

- outer detail: Kanagawa slate-blue;
- central body: `fujiWhite`;
- ring/event horizon: restrained copper/orange;
- existing action and footer highlights remain unchanged.

## Existing behavior

- Retain the six dashboard actions and exact command strings.
- Preserve Alpha's unlisted buffer behavior, file startup bypass, redirected-stdin bypass, and dashboard cleanup behavior.
- Preserve Kanagawa transparency, readable popup/list surfaces, lualine, bufferline, Telescope, Neo-tree, and mappings.

## Verification

1. Headless contract confirms no image plugin/module/asset reference remains.
2. Empty startup creates an Alpha dashboard with exactly six actions.
3. File and stdin startup never create the dashboard artwork.
4. Art highlight groups exist and are linked to the intended Kanagawa palette values.
5. Visual WezTerm check confirms the art is centered and does not clip at the normal terminal size.

## Non-goals

- Image rendering, animation, external image tooling, or color escape codes.
- Changes to WezTerm settings or any ordinary editing workflow.
