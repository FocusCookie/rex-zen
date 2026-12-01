# rex-zen

Zen mode for the Rex terminal: one shortcut puts an empty
margin on the left and right of the current tab, so your text sits in a centred
column. Press the shortcut again and the margins are gone.

```
normal                          zen mode
┌────────────────────────┐      ┌─────┬────────────┬─────┐
│ $ your shell           │      │     │ $ your     │     │
│                        │  →   │     │   shell    │     │
│                        │      │     │            │     │
└────────────────────────┘      └─────┴────────────┴─────┘
```

It is a single Lua file for the Rex config. It needs no other tool.

## Install

1. Copy `zen.lua` into your Rex config folder:

   ```sh
   cp zen.lua ~/.config/rex/zen.lua
   ```

2. Add these two lines to `~/.config/rex/init.lua` (see `init.example.lua`):

   ```lua
   require("zen")
   rex.bind("cmd+shift+z", "zen_toggle")
   ```

3. Load the new config:

   ```sh
   rex config reload
   ```

`rex config check` should now list one action and one binding, with no errors.

## Use

- Press the shortcut to turn zen mode on, press it again to turn it off.
- It works per tab. Other tabs stay as they are.
- Without a shortcut, from a shell inside Rex: `rex do zen_toggle`

## Settings

**Margin width.** Open `~/.config/rex/zen.lua` and change the number in this
line, then run `rex config reload`:

```lua
local SIDE = 0.25 -- share of window width per side
```

`SIDE` is the share of the window width that each margin takes. `0.25` gives
25% / 50% / 25%, `0.15` gives 15% / 70% / 15%. Keep it below `0.5`.

Zen mode that is already on keeps its old width. Turn it off and on again to
see the new value.

**A second width on another shortcut.** Pass `side` in the binding:

```lua
rex.bind("cmd+shift+x", "zen_toggle", { side = 0.15 })
```

**Shortcut keys.** Modifiers are `cmd`, `ctrl`, `alt` and `shift`. Keys follow
your keyboard layout. To name a physical key instead, write its code in square
brackets, for example `[KeyY]`. A shortcut you set inside the Rex app wins over
one from the config file.

## How it works

Rex has no setting for side margins that you can switch per tab, so zen mode
builds the margins out of panes.

1. **Turning on.** The action adds two empty panes, called spacers: one to the
   left and one to the right of the tab's whole layout. Each spacer has the
   label `zen-spacer`.
2. **The spacers stay blank.** A spacer does not run a shell. It runs a small
   command that hides the cursor, clears the screen, switches off typed-key
   display and then sleeps. So it shows nothing, even if you type into it.
3. **Setting the width.** The action sets the two borders so that each spacer
   takes `SIDE` of the window width.
4. **Turning off.** If the tab already has panes with the label `zen-spacer`,
   the action closes them instead. That label is the only state: nothing is
   written to a file, so zen mode cannot get out of step with what you see.

### Why the width is set three times

The Rex app has a setting "Autobalance Splits". Shortly after a pane is added,
it makes all panes the same size, which would turn the margins into equal
thirds. To get the last word, the action waits 0.2 seconds and sets both
borders again, three times in a row. This is why turning zen mode on takes
about half a second.

The wait uses the system `sleep` command, because Rex's own `rex.sleep` is not
available inside a config action.

## Limits

- The spacers are real panes. You can move the focus into one, and they show a
  pane header if pane headers are on.
- "Zoom Pane" in Rex hides the spacers, so zoom and zen mode do not combine.
- Not tested yet: tabs that already hold several panes, and how the margins
  behave when you resize the window.
- Made and tested on macOS with Rex 0.1.0-preview.37. The Rex Lua API is still
  a preview and may change.

## Licence

MIT, see `LICENSE`.
