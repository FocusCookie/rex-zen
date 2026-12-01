-- Example for ~/.config/rex/init.lua: load zen mode and give it a shortcut.

-- Loads zen.lua from the same folder and registers the "zen_toggle" action.
require("zen")

-- Pick one shortcut. Keys follow your keyboard layout.
rex.bind("cmd+shift+z", "zen_toggle")

-- A physical key, whatever the layout: [KeyY] is the key that types "z" on a
-- German (QWERTZ) keyboard.
-- rex.bind("alt+shift+[KeyY]", "zen_toggle")

-- A different margin width for one shortcut (here 15% per side):
-- rex.bind("cmd+shift+x", "zen_toggle", { side = 0.15 })
