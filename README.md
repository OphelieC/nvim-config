# Neovim Config

Personal Neovim configuration for macOS (Apple M1 Pro).

## Stack

- **Plugin manager:** Lazy.nvim
- **Theme:** Rose Pine (main)
- **AI assistant:** codecompanion.nvim → Ollama (local, no subscription)
  - Default model: qwen2.5-coder:14b (fast)
  - AFK model: qwen2.5-coder:32b (complex tasks)
- **LSP:** Mason + native vim.lsp (Neovim 0.11+)
  - pyright (Python)
  - ts_ls (JavaScript/TypeScript)
  - ruby_lsp (Ruby)
- **Autocompletion:** nvim-cmp + LuaSnip

## Plugins

| Plugin | Purpose |
|---|---|
| rose-pine/neovim | Colour theme |
| nvim-telescope/telescope.nvim | Fuzzy finder |
| tpope/vim-fugitive | Git client |
| mbbill/undotree | Visual undo history |
| nvim-tree/nvim-tree.lua | File explorer |
| williamboman/mason.nvim | LSP installer |
| neovim/nvim-lspconfig | LSP server configs |
| hrsh7th/nvim-cmp | Autocompletion |
| olimorris/codecompanion.nvim | AI coding assistant |

## Keybindings

Leader key: `Space`

### AI (codecompanion)
| Shortcut | Action |
|---|---|
| `Space + c + c` | Open AI chat |
| `Space + c + i` | Inline AI on selection (visual mode) |
| `Space + c + m` | Switch to 32b model (AFK mode) |
| `Space + c + s` | Switch back to 14b model |

### Navigation (Telescope)
| Shortcut | Action |
|---|---|
| `Space + f + f` | Fuzzy find files |
| `Space + f + g` | Search text across project |
| `Space + f + b` | Switch buffers |
| `Space + f + h` | Search help tags |

### File Explorer
| Shortcut | Action |
|---|---|
| `Space + e` | Toggle file explorer |
| `a` | New file (inside explorer) |
| `d` | Delete file (inside explorer) |
| `r` | Rename file (inside explorer) |

### LSP
| Shortcut | Action |
|---|---|
| `gd` | Go to definition |
| `K` | Hover documentation |
| `gr` | Find references |
| `Space + r + n` | Rename symbol |
| `Space + c + a` | Code action |
| `[d` | Previous error |
| `]d` | Next error |

### Git (vim-fugitive)
| Shortcut | Action |
|---|---|
| `Space + g + s` | Git status |
| `Space + g + b` | Git blame |
| `Space + g + d` | Git diff |
| `Space + g + c` | Git commit |
| `Space + g + p` | Git push |

### Other
| Shortcut | Action |
|---|---|
| `Space + u` | Toggle undotree |
| `Tab` | Next autocomplete suggestion |
| `Shift + Tab` | Previous autocomplete suggestion |
| `Enter` | Confirm autocomplete |
| `Ctrl + Space` | Trigger autocomplete |

## Prerequisites

```bash
brew install neovim ollama ripgrep node python ruby
ollama pull qwen2.5-coder:14b
ollama pull qwen2.5-coder:32b
```

## Installation

```bash
git clone git@github.com:OphelieC/nvim-config.git ~/workspace/nvim-config
ln -s ~/workspace/nvim-config/init.lua ~/.config/nvim/init.lua
```

Then open Neovim — Lazy.nvim will install all plugins automatically.
