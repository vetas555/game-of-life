---
phase: 01-core-game-engine
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - index.html
autonomous: true
user_setup: []

must_haves:
  truths:
    - Opening index.html in a browser shows a visible grid on Canvas
    - Alive and dead cells are visually distinguishable
    - Clicking the Step button advances the grid to the next generation per Conway's rules
    - A known pattern (e.g., blinker) evolves correctly across multiple steps
    - Code is split into a game engine module and a renderer module
  artifacts:
    - index.html with embedded CSS and JS
    - GameEngine class/module handling grid state, neighbor counting, next generation
    - CanvasRenderer class/module handling drawGrid and drawCells
    - Minimal UI controls (step button) wired to the engine
  key_links:
    - GameEngine.nextGeneration() correctly applies all 4 Conway rules
    - CanvasRenderer receives grid state and maps it to Canvas pixels
    - UI button click triggers engine step + renderer redraw
---

<objective>
Build a working Conway's Game of Life simulation in a single index.html file with embedded CSS and JavaScript. The deliverable runs in any modern browser, renders an 80x60 cell grid on HTML5 Canvas, and can advance generations via a manual Step button. Code is organized into two modules: GameEngine (grid state + rules) and CanvasRenderer (Canvas drawing).

Purpose: This is the foundational phase. Without a correct engine and renderer, no later phase (controls, deployment) can function.
Output: index.html containing all CSS and JS, with clean module separation.
</objective>

<execution_context>
@./.claude/get-shit-done/workflows/execute-plan.md
@./.claude/get-shit-done/templates/summary.md
</execution_context>

<context>
@.planning/PROJECT.md
@.planning/ROADMAP.md
@.planning/REQUIREMENTS.md
@.planning/STATE.md
</context>

<tasks>

<task type="auto">
  <name>Task 1: Create index.html shell with Canvas and embedded CSS</name>
  <files>index.html</files>
  <action>
Create index.html with:
1. A full HTML5 document structure.
2. A &lt;canvas&gt; element sized to 800x600 pixels (80 cols x 60 rows x 10px cell).
3. Embedded CSS in a &lt;style&gt; block:
   - Dark page background (#1a1a1a)
   - Canvas centered on page with a subtle border
   - Minimal control bar below canvas with a "Step" button
   - Clean, unobtrusive styling (no frameworks)
4. A &lt;script&gt; block at the bottom (modules will go here).

Do NOT add external CSS/JS files. Everything must be embedded for Phase 1.
  </action>
  <verify>Open index.html in a browser. Canvas element is visible, centered, and shows a dark background with the Step button below it.</verify>
  <done>index.html exists, renders a visible 800x600 canvas and a Step button.</done>
</task>

<task type="auto">
  <name>Task 2: Implement GameEngine module (grid state, neighbors, next generation)</name>
  <files>index.html</files>
  <action>
Inside the &lt;script&gt; block, implement a GameEngine class/module:

1. Constructor accepts {cols, rows} and initializes a 2D array grid (all dead = 0).
2. Method setCell(x, y, alive) — toggles a cell for seeding patterns.
3. Method countNeighbors(x, y) — counts alive neighbors with toroidal wrapping (edges wrap around).
   - Check all 8 directions: (-1,-1), (-1,0), (-1,1), (0,-1), (0,1), (1,-1), (1,0), (1,1).
   - Use modulo arithmetic for wrapping: (x + dx + cols) % cols.
4. Method nextGeneration() — computes the next grid state using Conway's 4 rules:
   - Live cell &lt; 2 neighbors → dies (underpopulation)
   - Live cell 2 or 3 neighbors → lives
   - Live cell &gt; 3 neighbors → dies (overpopulation)
   - Dead cell == 3 neighbors → becomes alive (reproduction)
   - Must compute next state from current state simultaneously (use a copy).
5. Method getGrid() — returns current grid for rendering.
6. Seed a simple test pattern in constructor or via a helper (e.g., a horizontal line of 3 cells for a blinker).

Use clear variable names and add concise comments for each rule.
Do NOT add any Canvas or DOM logic here — pure game state only.
  </action>
  <verify>
Run this quick check in browser console after loading index.html:
  const engine = new GameEngine({cols: 5, rows: 5});
  engine.setCell(1, 2, 1); engine.setCell(2, 2, 1); engine.setCell(3, 2, 1);
  engine.nextGeneration();
  console.log(engine.getGrid()[2][1], engine.getGrid()[2][2], engine.getGrid()[2][3]);
  // Expected: vertical blinker — (2,1)=1, (2,2)=1, (2,3)=1, all others 0
  </verify>
  <done>GameEngine class exists, neighbor counting works with wrapping, nextGeneration() produces correct blinker evolution.</done>
</task>

<task type="auto">
  <name>Task 3: Implement CanvasRenderer module and wire UI</name>
  <files>index.html</files>
  <action>
Inside the &lt;script&gt; block, implement a CanvasRenderer class/module:

1. Constructor accepts {canvas, engine, cellSize} and stores references.
2. Method drawGrid() — draws grid lines on Canvas:
   - Stroke color: #333 (subtle)
   - Draw vertical lines every cellSize pixels
   - Draw horizontal lines every cellSize pixels
3. Method drawCells() — fills alive cells:
   - Alive color: #00ff88 (bright green)
   - Dead color: transparent (show canvas background)
   - Iterate engine.getGrid(), fillRect for each alive cell
4. Method render() — calls drawGrid() then drawCells()

Wire the UI:
1. On DOMContentLoaded, instantiate GameEngine({cols: 80, rows: 60}) and CanvasRenderer({canvas, engine, cellSize: 10}).
2. Seed a blinker pattern near center for immediate visual feedback.
3. Call renderer.render() once on load.
4. Wire the Step button to call engine.nextGeneration() then renderer.render().

Ensure the canvas 2D context is obtained with canvas.getContext('2d').
Use requestAnimationFrame only if needed; direct render() calls are fine for manual stepping.
  </action>
  <verify>
1. Open index.html in browser. A grid with a horizontal line of 3 green cells is visible near center.
2. Click Step. The line rotates to vertical.
3. Click Step again. The line rotates back to horizontal.
4. Grid lines remain visible after each step.
  </verify>
  <done>CanvasRenderer draws grid and cells correctly. Step button advances generations. Blinker oscillates as expected.</done>
</task>

</tasks>

<verification>
1. Open index.html in Chrome/Firefox/Safari. Grid renders at 800x600.
2. Alive cells are bright green (#00ff88), dead cells show dark background.
3. Click Step repeatedly — blinker toggles horizontal/vertical every step.
4. Open browser DevTools console, run the GameEngine blinker test from Task 2 verify block. Passes.
5. Inspect index.html source — confirm GameEngine and CanvasRenderer are separate logical modules within the script.
</verification>

<success_criteria>
- index.html is a single self-contained file with embedded CSS and JS
- Grid displays 80x60 cells at 10px each, total 800x600 canvas
- Conway's rules produce correct next-generation states (verified with blinker)
- Step button advances one generation and redraws
- Game logic and rendering are in separate modules/classes
- No external dependencies
</success_criteria>

<output>
After completion, create `.planning/phases/01-core-game-engine/01-SUMMARY.md` describing what was built and any deviations.
</output>
