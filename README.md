<p align="center">
  <h2 align="center">Yet Another Nvim Config</h2>
</p>

<p align="center">A <b>Modular & High-performance</b> set of configurations for Nvim which is written all <b><i>by hand</i></b></p>

<p align="center">
  <a href="https://github.com/aurora0x27/nvim-config">
    <img alt="GitHub Repo stars" src="https://img.shields.io/github/stars/aurora0x27/nvim-config?style=for-the-badge&logo=github&logoColor=D9E0EE&label=github&labelColor=302D41&color=C9CBFF">
  </a>
  <a href="https://codeberg.org/aurora0x27/nvim-config">
    <img alt="Gitea Stars" src="https://img.shields.io/gitea/stars/aurora0x27/nvim-config?gitea_url=https%3A%2F%2Fcodeberg.org&style=for-the-badge&logo=Codeberg&logoColor=D9E0EE&label=codeberg&labelColor=302D41&color=C9CBFF">
  </a>
  <a href="https://codeberg.org/aurora0x27/nvim-config/src/branch/main/LICENSE">
    <img alt="Static Badge" src="https://img.shields.io/badge/license-mit-DDB6F2?style=for-the-badge&logo=opensourceinitiative&logoColor=D9E0EE&label=license&labelColor=302D41">
  </a>
</p>

> [!WARNING]
>
> This is a branch that won't merge back to `main`, it will be deprecated soon.

## Why this is different

Most configs are a list of plugins plus options. This one is **tuned around a workflow**:

- **Configurable as data, not code.** A single user-level `nvimrc.json` plus env vars drive everything — features, languages, diagnostics. A workspace may optionally merge its own patch config and runtime files. No hunting through Lua.
- **Fewer plugins, hand-tuned behavior.** Notifications, messages, the command line, tabs, and sessions are reimplemented from scratch to fit this workflow.

Plus the usual — completion, fuzzy finder, Treesitter, LSP, formatting, statusline. Nothing exotic to list.

## Showcase

![Dashboard](./doc/img/Dashboard.webp)

![Workspace](./doc/img/Workspace.webp)

## Requirements

Some binaries should be installed before launching the configuration.

- `node` and `yarn` for markdown previewer

- `websocat` for typst previewer

- `rg` for fuzzy finder

- `fzf` for fuzzy finder

- `gcc/clang` anyways, a c compiler for tree-sitter parser compilation

- `tree-sitter` required by nvim-treesitter

- `fcitx5-remote` _Linux,MacOS_ for ime-switcher

- `win32yank.exe` _Windows_ for system clipboard support

- `cargo` full rust toolchain, **optionally** required by blink.cmp

> [!CAUTION]
>
> This configuration only works with **nvim >= 0.12**

## Try it now

You can try it immediately without replacing your origin configurations.

```bash
./venv # Launch a virtual env shell, it's actually a sanbox shell that isolates plugins, cache and runtime file

nvim     # Launch neovim on this config, without making changes to your ~/.local/share
```

- `venv` usage:
  - Run `./venv -h` to see all options.
  - Use `NVIM_BINARY` to assign _absolute path_ for nvim binary `NVIM_BINARY=/opt/nvim@fresh/bin/nvim ./venv`
  - The sandbox launches fish by default; use `-sh zsh` to launch a zsh shell instead.
  - Use `-prof-count` and `-prof-warmup` to configure the `prof-startup` command.

Or, you may download the repo to `~/.config/<name>`, and run `NVIM_APPNAME=<name> nvim` to launch

## Profile Options

Some features are optional, controlled by a JSON file -- `nvimrc.json`, this file should be placed under your config
dir. Values are resolved in this order: built-in defaults → global `nvimrc.json` → workspace patch `nvimrc.json` →
`NVIM_*` environment variables. Keys absent from a file fall back to the previous level, and a string may use `$@` to
inherit the value resolved so far. Here're customizable items:

<!-- docgen@profile -->

- **Big File**
  - _`bigfile_size_byte`_ — buffer byte size that triggers bigfile mode
    - Type: `number`
    - Env: `NVIM_BIGFILE_SIZE_BYTE`
    - Defaults: `2097152`

  - _`bigfile_size_line`_ — line count that triggers bigfile mode
    - Type: `number`
    - Env: `NVIM_BIGFILE_SIZE_LINE`
    - Defaults: `100000`

- **Lang**
  - _`lang_blacklist`_ — languages to remove from the whitelist candidate set, split by ','
    - Type: `string`
    - Env: `NVIM_LANG_BLACKLIST`
    - Defaults: `''`

  - _`lang_levels`_ — lang feature config.
    syntax: string `c:full;cpp:none;rust:none,+lsp,+ts;` means enable full
    feature for c, disable all features for cpp, enable tree-sitter and lsp,
    disable formatter for rust. `full` sets all features true, `none` sets all false,
    `reset` clears overrides.
    - Type: `string`
    - Env: `NVIM_LANG_LEVELS`
    - Defaults: `''`

  - _`lang_whitelist`_ — candidate languages to enable; empty means none, 'all' means every language; split by ','
    - Type: `string`
    - Env: `NVIM_LANG_WHITELIST`
    - Defaults: `''`

- **LSP**
  - _`clang_format_path`_ — assign `clang-format` binary path
    - Type: `string`
    - Env: `NVIM_CLANG_FORMAT_PATH`
    - Defaults: `'clang-format'`

  - _`clangd_path`_ — assign `clangd` binary path
    - Type: `string`
    - Env: `NVIM_CLANGD_PATH`
    - Defaults: `'clangd'`

  - _`enable_inlay_hint`_ — default enable lsp inlay hint if has capability
    - Type: `boolean`
    - Env: `NVIM_ENABLE_INLAY_HINT`
    - Defaults: `false`

  - _`use_clice`_ — use `clice` as cpp language server
    - Type: `boolean`
    - Env: `NVIM_USE_CLICE`
    - Defaults: `false`

  - _`use_emmylua_ls`_ — use `emmylua_ls` as lua language server
    - Type: `boolean`
    - Env: `NVIM_USE_EMMYLUA_LS`
    - Defaults: `false`

- **Misc**
  - _`blink_use_binary`_ — blink.cmp use prebuild binary instead of building
    - Type: `boolean`
    - Env: `NVIM_BLINK_USE_BINARY`
    - Defaults: `true`

- **Persistence**
  - _`persist_local_dir`_ — Workspace-relative directory used to store local persistence data.
    - Type: `string`
    - Env: `NVIM_PERSIST_LOCAL_DIR`
    - Defaults: `'.cache/nvim/'`

  - _`persist_local_mode`_ — Store selected persistence features in the current workspace. Supported items: `session|undo|shada|swap|wb`.
    - Type: `string`
    - Env: `NVIM_PERSIST_LOCAL_MODE`
    - Defaults: `'none'`

  - _`persist_mode`_ — Enable persistence features. Supported items: `session|undo|shada|swap|wb`.
    - Type: `string`
    - Env: `NVIM_PERSIST_MODE`
    - Defaults: `'none'`

- **QoL**
  - _`disable_im_switch`_ — disable auto im switcher
    - Type: `boolean`
    - Env: `NVIM_DISABLE_IM_SWITCH`
    - Defaults: `false`

  - _`shctl_opt_base`_ — Base option override for `sh` plugin
    - Type: `string`
    - Env: `NVIM_SHCTL_OPT_BASE`
    - Defaults: `'interp=fish,'`

  - _`use_neogit`_ — use [`neogit`](https://github.com/neogitorg/neogit) as enhanced git client
    - Type: `boolean`
    - Env: `NVIM_USE_NEOGIT`
    - Defaults: `false`

  - _`use_ufo_as_fold_provider`_ — use [`nvim-ufo`](https://github.com/kevinhwang91/nvim-ufo) as fold provider to get better code fold experience
    - Type: `boolean`
    - Env: `NVIM_USE_UFO_AS_FOLD_PROVIDER`
    - Defaults: `false`

- **Terminal**
  - _`integrated_terminal_shell`_ — choose integrated terminal shell, default zsh
    - Type: `string`
    - Env: `NVIM_INTEGRATED_TERMINAL_SHELL`
    - Defaults: `'zsh'`

- **UI**
  - _`dashboard_art_name`_ — choose an ascii art on dashboard
    - Type: `DashboardArtName`
    - Env: `NVIM_DASHBOARD_ART_NAME`
    - Defaults: `'Ayanami Rei'`
    - Values:
      - `DoomNvim`
      - `Ayanami Rei`
      - `Vscode`
      - `Saturn`
      - `Saiba Momoi`
      - `Lenin`
      - `Default`

  - _`diagnose_level`_ — minimal level of diagnostic messages to display
    - Type: `DiagnoseLevel`
    - Env: `NVIM_DIAGNOSE_LEVEL`
    - Defaults: `'hint'`
    - Values:
      - `hint`
      - `info`
      - `warn`
      - `error`

  - _`diagnose_mode`_ — diagnose display level.
    options are `'inline'|'detailed'|'pretty'`, `inline` means use virtual text
    to display diagnostic messages, `detailed` means use extra virtual lines,
    `pretty` means use extra plugin -- `tiny-inline-diagnostic` to display
    - Type: `DiagnoseMode`
    - Env: `NVIM_DIAGNOSE_MODE`
    - Defaults: `'inline'`
    - Values:
      - `inline`
      - `pretty`
      - `detailed`

  - _`diagnose_with_fancy_underline`_ — use fancy curl underline. **need terminal and tmux support**
    - Type: `boolean`
    - Env: `NVIM_DIAGNOSE_WITH_FANCY_UNDERLINE`
    - Defaults: `false`

  - _`enable_current_line_blame`_ — enable virtual text line blame at the end of line
    - Type: `boolean`
    - Env: `NVIM_ENABLE_CURRENT_LINE_BLAME`
    - Defaults: `false`

  - _`enable_relative_lnum`_ — use relative number
    - Type: `boolean`
    - Env: `NVIM_ENABLE_RELATIVE_LNUM`
    - Defaults: `false`

  - _`enable_sticky_buffer`_ — enable sticky buffer for each window
    - Type: `boolean`
    - Env: `NVIM_ENABLE_STICKY_BUFFER`
    - Defaults: `false`

  - _`statline_scrollbar_style`_ — heirline scroll bar style, which displays cursor position
    - Type: `StatusScrollbarStyle`
    - Env: `NVIM_STATLINE_SCROLLBAR_STYLE`
    - Defaults: `'moon'`
    - Values:
      - `sbar`
      - `circle`
      - `moon`

  - _`transparent_mode`_ — enable transparent mode
    - Type: `boolean`
    - Env: `NVIM_TRANSPARENT_MODE`
    - Defaults: `false`

- **Workspace**
  - _`allow_workspace_patch`_ — load executable runtime files from the workspace patch
    - Type: `boolean`
    - Env: `NVIM_ALLOW_WORKSPACE_PATCH`
    - Defaults: `false`

<!-- enddoc@profile -->

> [!NOTE]
>
> Environment variables are still available. They have higher priority than JSON configured values.

## Workspace patch

A workspace can extend the runtime from `.nvim/` or `.vscode/nvim/`. When
`allow_workspace_patch` is enabled, its `plugin/`, `after/plugin/`, and other
runtime files are loaded normally. Workspace patch code is executable: only
enable it for trusted workspaces. See
[doc/arch/workspace.md](./doc/arch/workspace.md).

## License [MIT](./LICENSE)
