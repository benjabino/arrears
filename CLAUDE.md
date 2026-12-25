# Arrears

Godot 4.7.2 game for iPhone, landscape. Every push to `main` builds the app and sends it to TestFlight, so bundle changes into one push.

- `src/mortmain.gd` is the city: every building, prop, coin, guard and wire is placed there by hand. After changing it run `godot --headless -s tools/bake.gd` (geometry, collision and light, about 15 seconds).
- `src/kit.gd` modelling kit. Pattern numbers match the `pat==` branches in `src/world.gdshader`.
- `src/player.gd` the glove. `src/game.gd` guards, items and what vanishes. `src/hud.gd` interface. `src/words.gd` all writing.
- `tools/sfx.py` makes every sound and the music.
- Anything true red goes in the `red` or `redbounce` layer: it disappears when red is repossessed. Never put the only way somewhere on it.

Before pushing run `godot --headless --fixed-fps 60 -s tools/bot.gd -- bot`. A bot plays every route; it must end with `failures: 0` and no `SCRIPT ERROR`. If a route moves, move its waypoints.

GDScript trap: `else`/`elif` on the line after a one-line `if a: x; if b: y` binds to the inner `if`.

## Every build goes past the city critic

1. Run `GODOT=<godot 4.7.2> tools/look.sh <scratch folder>`.
2. Give the folder and version number to the `city-critic` agent. Do not tell it what changed, what you think, or what score is hoped for.
3. Tell the user the rating, the change, and its top fix, flattering or not. Commit `critic/scores.md` with the build.
