Export a selection of your factory as a Lua table. Each entry contains the entity's internal name, position (x, y) and direction.

**How to use**

1. Choose **Dump Entities Planner** from the shortcut bar. If it is hidden, enable it in the shortcut list.
2. Drag over the area you want to export. Only entities belonging to your force are included.
3. Open `script-output/dump_entities.lua` in your Factorio user data directory.

Each selection overwrites the previous export. Rename the file before making another selection if you want to keep both. This is a data export, not a blueprint: it does not save inventories, recipes or wiring.
