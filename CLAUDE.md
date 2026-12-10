# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Zsh plugin that creates a customizable F-key (F1-F12) shortcut toolbar for tmux. Users define shortcuts in a YAML configuration file, and a Python script (`generate.py`, needs PyYAML) generates the corresponding Zsh code that binds tmux key handlers and updates the tmux status bar.

## Architecture

### Configuration Pipeline

1. User creates `~/.tmux-keys.yaml` with view definitions and key bindings
2. On plugin load, `tmux-keys.plugin.zsh` checks if config has changed (via file timestamp comparison)
3. If changed (or no cache exists), `generate.py` reads YAML and generates Zsh code with MD5-hashed function names
4. Generated code is cached to `${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh`
5. Plugin sources the cached file, which sets up tmux key bindings and status bar

The caching mechanism avoids unnecessary Python invocations on every shell startup.

### Key Components

**tmux-keys.plugin.zsh** (25 lines): Entry point that manages caching and generation
- Only runs inside tmux sessions (returns early if `$TMUX` is unset)
- Uses file timestamp comparison: `[[ "$STAT_CACHE_FILE" -nt "${HOME}/.tmux-keys.yaml" ]]`
- Sources `tmux-keys.example.zsh` directly (without caching it, so generation is retried on the next start) if `generate.py` fails
- Copies example config if `~/.tmux-keys.yaml` doesn't exist
- Follows Zsh Plugin Standard for `$0` handling 

**generate.py**: YAML config to Zsh code transpiler
- **Structure**: `COLOR_MAP`, `get_random_color()`, `md5()`, `load_config()`, `render_action()`, `render_view()`, `render_script()`, `main()`
- Parses the first existing config candidate (or `TMUX_KEYS_CONFIG`) using PyYAML
- Generates view functions with MD5-hashed names to avoid conflicts (e.g., `a02c83a7dbd96295beaefb72c2bee2de_view`)
- Creates three helper functions in output: `unbind_keys()`, `create_key()`, `set_status()`
- Outputs executable Zsh script with case statement for view routing

**Generated output structure**:
- Global variable `left_status` accumulates status bar content
- Each view becomes a function that:
  1. Calls `unbind_keys()` to clear all F1-F12 bindings
  2. Calls `create_key()` for each action (up to 12)
  3. Appends formatted segments to `left_status`
  4. Calls `set_status()` to update tmux status bar
- Case statement at end routes view names to their hash functions

### Action Types

The config supports 5 action types, each generating different tmux commands:

| Type | Generated tmux command | Use case |
|------|----------------------|----------|
| `view` | `run-shell 'zsh <cache> <view_hash>_view'` | Navigate to another F-key view |
| `exec` | `send-keys <key> '<action>\n'` | Execute command (with Enter) |
| `insert` | `send-keys <key> '<action>'` | Insert text (without Enter) |
| `tmux` | `<action>` | Raw tmux command (e.g., `previous-window`) |
| `popup` | `display-popup -w '80%' -h '80%' <action>` | Show command in popup window |

### Color System

View items can specify colors from a predefined map (tmux 256-color palette indices):
- Basic: `red`(1), `green`(2), `yellow`(3), `blue`(4), `magenta`(5), `cyan`(6)
- Extended: `rose`(9), `chartreuse`(10), `orange`(11), `azure`(12), `violet`(13), `springgreen`(14)
- Random color assigned if none specified via `get_random_color()`

Status bar format: `#[bg=colour8,fg=colour15,bold] <num> #[bg=colour<N>,fg=colour0,bold] <label> #[fg=default,bg=default]`

### Dynamic Titles

Actions support dynamic titles via `title_exec` property:
- If `title_exec` is set, it's executed as a shell command and output used as title
- Falls back to `title` property if set
- Falls back to `action` value if neither is set

Example:
```yaml
- action: "git status"
  type: exec
  title_exec: "git branch --show-current"  # Shows current branch name
```

### Flash Effect

Controlled via `sh` property in config (default: `true` for exec/insert/popup, `false` for view):
- When `sh: true` (or not specified for exec/insert/popup): shows flash message
- When `sh: false`: no flash effect
- Generates: `display -d 600 '#[fill=colour0 bg=colour${5} align=centre] ${2} '`
- Shows centered flash message for 600ms (hardcoded in `create_key()` function)

## Code Structure (generate.py)

- `COLOR_MAP`: named colours to tmux palette indices; `get_random_color()` picks one when none is given
- `load_config()` / `resolve_config_path()`: YAML loading and config lookup (`TMUX_KEYS_CONFIG` override)
- `render_action()` / `render_view()` / `render_script()`: build the Zsh script; `render_script()` holds the `unbind_keys()`, `create_key()`, `set_status()` templates
- `main()`: writes the script atomically to `TMUX_KEYS_CACHE` (default: the ZPM cache directory)

Invalid configuration aborts with `SystemExit` and a message; the plugin then falls back to the example.

## Testing Changes

No formal test suite exists. To test modifications:

1. **Edit config**: `vim ~/.tmux-keys.yaml`
2. **Force regeneration**: `rm ${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh`
3. **Reload plugin**: `source ~/.zshrc` (or restart zsh)
4. **Inspect generated code**: `cat ${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh`
5. **Verify tmux bindings**: `tmux list-keys -N | grep F[0-9]`
6. **Check status bar**: Look at bottom-right of tmux window

### Testing generate.py Changes

```bash
# Test YAML parsing
python3 generate.py

# Check output
cat "${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh"

# Test with malformed YAML
echo "invalid: [" > ~/.tmux-keys.yaml
python3 generate.py  # Should exit with error message

# Restore valid config
cp tmux-keys.example.yaml ~/.tmux-keys.yaml
```

If `generate.py` crashes, the plugin falls back to `tmux-keys.example.zsh`.

## Development Workflow

### Modifying the Generator (generate.py)

When editing `generate.py`:
- **Output is Zsh, not Bash**: Different array syntax, parameter expansion, etc.
- **Escape special chars**: The template is a Python string; keep `# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Zsh plugin that creates a customizable F-key (F1-F12) shortcut toolbar for tmux. Users define shortcuts in a YAML configuration file, and a Python script (`generate.py`, needs PyYAML) generates the corresponding Zsh code that binds tmux key handlers and updates the tmux status bar.

## Architecture

### Configuration Pipeline

1. User creates `~/.tmux-keys.yaml` with view definitions and key bindings
2. On plugin load, `tmux-keys.plugin.zsh` checks if config has changed (via file timestamp comparison)
3. If changed (or no cache exists), `generate.py` reads YAML and generates Zsh code with MD5-hashed function names
4. Generated code is cached to `${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh`
5. Plugin sources the cached file, which sets up tmux key bindings and status bar

The caching mechanism avoids unnecessary Python invocations on every shell startup.

### Key Components

**tmux-keys.plugin.zsh** (25 lines): Entry point that manages caching and generation
- Only runs inside tmux sessions (returns early if `$TMUX` is unset)
- Uses file timestamp comparison: `[[ "$STAT_CACHE_FILE" -nt "${HOME}/.tmux-keys.yaml" ]]`
- Sources `tmux-keys.example.zsh` directly (without caching it, so generation is retried on the next start) if `generate.py` fails
- Copies example config if `~/.tmux-keys.yaml` doesn't exist
- Follows Zsh Plugin Standard for `$0` handling 

**generate.py**: YAML config to Zsh code transpiler
- **Structure**: `COLOR_MAP`, `get_random_color()`, `md5()`, `load_config()`, `render_action()`, `render_view()`, `render_script()`, `main()`
- Parses the first existing config candidate (or `TMUX_KEYS_CONFIG`) using PyYAML
- Generates view functions with MD5-hashed names to avoid conflicts (e.g., `a02c83a7dbd96295beaefb72c2bee2de_view`)
- Creates three helper functions in output: `unbind_keys()`, `create_key()`, `set_status()`
- Outputs executable Zsh script with case statement for view routing

**Generated output structure**:
- Global variable `left_status` accumulates status bar content
- Each view becomes a function that:
  1. Calls `unbind_keys()` to clear all F1-F12 bindings
  2. Calls `create_key()` for each action (up to 12)
  3. Appends formatted segments to `left_status`
  4. Calls `set_status()` to update tmux status bar
- Case statement at end routes view names to their hash functions

### Action Types

The config supports 5 action types, each generating different tmux commands:

| Type | Generated tmux command | Use case |
|------|----------------------|----------|
| `view` | `run-shell 'zsh <cache> <view_hash>_view'` | Navigate to another F-key view |
| `exec` | `send-keys <key> '<action>\n'` | Execute command (with Enter) |
| `insert` | `send-keys <key> '<action>'` | Insert text (without Enter) |
| `tmux` | `<action>` | Raw tmux command (e.g., `previous-window`) |
| `popup` | `display-popup -w '80%' -h '80%' <action>` | Show command in popup window |

### Color System

View items can specify colors from a predefined map (tmux 256-color palette indices):
- Basic: `red`(1), `green`(2), `yellow`(3), `blue`(4), `magenta`(5), `cyan`(6)
- Extended: `rose`(9), `chartreuse`(10), `orange`(11), `azure`(12), `violet`(13), `springgreen`(14)
- Random color assigned if none specified via `get_random_color()`

Status bar format: `#[bg=colour8,fg=colour15,bold] <num> #[bg=colour<N>,fg=colour0,bold] <label> #[fg=default,bg=default]`

### Dynamic Titles

Actions support dynamic titles via `title_exec` property:
- If `title_exec` is set, it's executed as a shell command and output used as title
- Falls back to `title` property if set
- Falls back to `action` value if neither is set

Example:
```yaml
- action: "git status"
  type: exec
  title_exec: "git branch --show-current"  # Shows current branch name
```

### Flash Effect

Controlled via `sh` property in config (default: `true` for exec/insert/popup, `false` for view):
- When `sh: true` (or not specified for exec/insert/popup): shows flash message
- When `sh: false`: no flash effect
- Generates: `display -d 600 '#[fill=colour0 bg=colour${5} align=centre] ${2} '`
- Shows centered flash message for 600ms (hardcoded in `create_key()` function)

## Code Structure (generate.py)

- `COLOR_MAP`: named colours to tmux palette indices; `get_random_color()` picks one when none is given
- `load_config()` / `resolve_config_path()`: YAML loading and config lookup (`TMUX_KEYS_CONFIG` override)
- `render_action()` / `render_view()` / `render_script()`: build the Zsh script; `render_script()` holds the `unbind_keys()`, `create_key()`, `set_status()` templates
- `main()`: writes the script atomically to `TMUX_KEYS_CACHE` (default: the ZPM cache directory)

Invalid configuration aborts with `SystemExit` and a message; the plugin then falls back to the example.

## Testing Changes

No formal test suite exists. To test modifications:

1. **Edit config**: `vim ~/.tmux-keys.yaml`
2. **Force regeneration**: `rm ${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh`
3. **Reload plugin**: `source ~/.zshrc` (or restart zsh)
4. **Inspect generated code**: `cat ${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh`
5. **Verify tmux bindings**: `tmux list-keys -N | grep F[0-9]`
6. **Check status bar**: Look at bottom-right of tmux window

### Testing generate.py Changes

```bash
# Test YAML parsing
python3 generate.py

# Check output
cat "${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh"

# Test with malformed YAML
echo "invalid: [" > ~/.tmux-keys.yaml
python3 generate.py  # Should exit with error message

# Restore valid config
cp tmux-keys.example.yaml ~/.tmux-keys.yaml
```

If `generate.py` crashes, the plugin falls back to `tmux-keys.example.zsh`.

## Development Workflow

### Modifying the Generator (generate.py)

When editing `generate.py`:
- **Output is Zsh, not Bash**: Different array syntax, parameter expansion, etc.
 and `\` in the generated Zsh intact
- **Test edge cases**: Empty views, missing titles, unknown colors, invalid action types
- **Hardcoded values**: Flash duration (600ms) and popup size (80%) are hardcoded in the script template
- **Template structure**: Keep generated Zsh code readable (indentation, spacing)

**Key areas**:
- **Action type chain in `render_action()`**: Maps action types to `create_key()` parameters
- **Title resolution in `render_action()`**: Handles `title_exec`, `title`, or falls back to `action`
- **Flash logic in `render_action()`**: Uses `action.sh` property to control flash effect
- **Helper functions template in `render_script()`**: The Zsh `unbind_keys()`, `create_key()`, `set_status()` functions

### Modifying the Plugin Loader (tmux-keys.plugin.zsh)

When editing `tmux-keys.plugin.zsh`:
- **Respect plugin standard**: The header handles `$0` correctly for all plugin managers
- **Cache location**: Must be private to the user (`ZSH_TMP_DIR`, else `$XDG_RUNTIME_DIR` / `$TMPDIR` plus `zsh-${UID}`)
- **TMUX check**: Always verify `$TMUX` is set
- **Error handling**: Fall back to sourcing the example when `generate.py` fails; never cache the fallback
- **Cache dir safety**: Create it with mode 700 and source from it only if it is owned by the user and not a symlink

### Adding New Action Types

To add a new action type (e.g., `copy` for clipboard):

1. **Add a branch to the action type chain in `render_action()`**:
   ```python
   elif action_type == "copy":
       action_target = f"{quote_single(action_value)} 'copy'"
   ```

2. **Update the `create_key()` function template in `render_script()`**:
   ```sh
   elif [ "$4" = "copy" ]; then
     tmux_action="run-shell 'echo $3 | xclip -selection clipboard'"
   ```

3. **Update documentation**:
   - Add to README.md action types table
   - Add example to tmux-keys.example.yaml
   - Update CLAUDE.md architecture section

4. **Test thoroughly** with various inputs

### Adding New Colors

1. Add to `COLOR_MAP` in generate.py
2. Add to README.md available colors section
3. Use tmux's 256-color palette indices (0-255)

## Common Tasks

### Debugging Generated Code

The generated code uses MD5 hashes for function names. To debug:

```bash
# Find view hash
echo -n "Main" | md5sum
# a02c83a7dbd96295beaefb72c2bee2de

# Search in generated file
grep "a02c83a7dbd96295beaefb72c2bee2de_view" "${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh"
```

### Changing Flash Duration or Popup Size

These values are hardcoded in the script template. Search and replace in generate.py:

- **Flash duration**: Find `display -d 600` in line 112, change `600` to desired milliseconds
- **Popup size**: Find `display-popup -w '80%' -h '80%'` in line 124, change `80%` to desired percentage

### Cache Management

```bash
# View cache location
echo "${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh"

# Clear cache
rm "${ZSH_TMP_DIR:-${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/zsh-${UID}}/tmux-keys.zsh"

# Force regeneration
touch ~/.tmux-keys.yaml
```

## Known Constraints & Limitations

- **Python 3 with PyYAML required**: Only for config generation, not runtime
- **Tmux-only**: Plugin returns early if not in tmux session
- **12 keys maximum**: Limited to F1-F12 (hardware constraint)
- **View names hashed**: Generated function names are MD5 hashes (collision possible but unlikely)
- **No YAML validation**: Invalid configs cause cryptic errors or silent failures
- **No error handling**: generate.py has no try-catch; errors crash the script (plugin falls back to example)
- **Status bar overwrites**: Sets `status-right`, may conflict with other plugins
- **No nested views**: Views are flat; no sub-menus or hierarchies
- **Flash timing global**: All flash effects use same hardcoded duration (600ms)
- **Hardcoded values**: Popup size (80%) and flash duration are not configurable without editing code

## Potential Improvements

- Add JSON schema validation for YAML config
- Support custom F-key ranges (e.g., F1-F8 only)
- Add `--dry-run` flag to generate.py for testing
- Implement view history/navigation stack
- Add TypeScript types for better IDE support
- Support environment variable expansion in actions
- Add logging/debug mode for troubleshooting
- Extract hardcoded values (flash duration, popup size) into constants
- Add try-catch error handling with meaningful error messages
- Refactor into separate template generator functions for better maintainability
