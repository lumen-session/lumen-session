# CLAUDE.md

- This repository assembles Lumen: each part lives in its own repository of `lumen-session` (`components.txt`).
  A change goes to the repository that owns the code; never put program code here.
- Contract between repositories: programs install to `bin/`, Python modules to `share/lumen-wm/`, themes to
  `share/themes/`; each repository has its own translation domain (its name) and `tests/run.sh PREFIX`.
  Modules shared by several programs belong in `lumen-common`.
- A new runtime dependency goes in `tools/install-deps`.
- `./fetch.sh && ./build.sh PREFIX && ./test.sh PREFIX` builds and tests everything.
- Commits and pull request titles are semantic (`feat(shelf): …`, `fix(menu): …`, `docs: …`).
