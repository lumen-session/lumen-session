# Lumen in one repository per part

**Why:** single responsibility and less complexity: each part is built, tested and read on its own.

**Approaches:** (A) one repository per part, 19 in all: clearest ownership, but a change to `lumen-common` may need
pull requests in several. (B) eight, by area: less upkeep, but "apps" and "shell" stay mixed. **A was chosen.**

**Decisions**
- History is kept per file (`git filter-repo` on `madkoding/lumen-wm` at main).
- Installed paths do not change, so no program changes.
- The shelf, snap layouts, tray and menus are C inside the window manager and stay in `lumen-wm`; making them
  separate processes is a redesign, not part of this split.
- `madkoding/lumen-wm` is left as it is until the new repositories have proven themselves.
- Kitty (`agent-qwen`) is a project of its own that integrates with Lumen.
