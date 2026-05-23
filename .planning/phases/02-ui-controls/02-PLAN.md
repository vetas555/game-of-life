---
phase: 02-ui-controls
plan: 01
type: execute
wave: 1
depends_on: []
files_modified: [index.html]
autonomous: true
user_setup: []

must_haves:
  truths:
    - User can start continuous simulation by pressing a Play button
    - User can stop continuous simulation by pressing a Pause button
    - User can advance one generation manually by pressing a Step button
    - User can reset the grid to empty by pressing a Reset button
    - User can select simulation speed (slow / normal / fast) and see the effect
    - User can click on any cell to toggle alive/dead when simulation is paused
    - Controls respond immediately to user input with no perceptible delay
  artifacts:
    - index.html with control bar UI (Play, Pause, Step, Reset buttons)
    - index.html with speed selector (Slow/Normal/Fast)
    - index.html with click-to-toggle cell interaction on canvas
    - Game loop using requestAnimationFrame with variable timestep
    - Event wiring between all controls and game engine
  key_links:
    - Play/Pause button state ↔ game loop running/stopped
    - Speed selector value ↔ milliseconds between generations
    - Canvas click coordinates ↔ grid cell (x, y) mapping
    - Cell toggle only enabled when simulation is paused
    - Reset button clears grid and stops any running simulation
---

<objective>
Add interactive playback controls and cell-editing to the existing Conway's Game of Life single-page application.

Purpose: Phase 1 delivered a static grid with a single Step button. This plan transforms it into an interactive simulation that users can play, pause, speed-control, reset, and edit.
Output: Updated index.html with full control bar, game loop, speed control, and click-to-toggle cells.
</objective>

<execution_context>
@./.claude/get-shit-done/workflows/execute-plan.md
@./.claude/get-shit-done/templates/summary.md
</execution_context>

<context>
@.planning/PROJECT.md
@.planning/ROADMAP.md
@.planning/STATE.md
@./index.html
</context>

<tasks>

<task type="auto">
  <name>Task 1: Add control bar UI and game loop with Play/Pause/Step/Reset</name>
  <files>index.html</files>
  <action>
    Update index.html to add a full control bar with Play, Pause, Step, and Reset buttons.

    1. In the HTML controls div, replace the single Step button with:
       - Play button (id="playBtn")
       - Pause button (id="pauseBtn")
       - Step button (id="stepBtn")
       - Reset button (id="resetBtn")

    2. Add CSS for the new buttons to match existing dark theme. Use the same
       button styling already present. Add a `.controls` flex layout that
       accommodates 4 buttons with gap.

    3. In the JavaScript App Initialization section, add game loop state:
       - `isRunning` boolean (false initially)
       - `animationId` to store requestAnimationFrame handle
       - `lastFrameTime` for timestep tracking

    4. Implement `startSimulation()`:
       - Sets `isRunning = true`
       - Calls `requestAnimationFrame(gameLoop)`
       - Updates button states: disable Play, enable Pause

    5. Implement `stopSimulation()`:
       - Sets `isRunning = false`
       - Calls `cancelAnimationFrame(animationId)` if set
       - Updates button states: enable Play, disable Pause

    6. Implement `gameLoop(timestamp)`:
       - If not `isRunning`, return immediately
       - Track elapsed time since last generation
       - When elapsed >= current speed interval, call `engine.nextGeneration()` and `renderer.render()`
       - Reset elapsed tracker
       - Schedule next frame with `requestAnimationFrame(gameLoop)`

    7. Implement `resetGrid()`:
       - Call `stopSimulation()` first
       - Create a fresh `GameEngine` instance with same dimensions
       - Reassign to the `engine` variable
       - Update renderer to use new engine
       - Call `renderer.render()`

    8. Wire all button click handlers in DOMContentLoaded:
       - Play → startSimulation()
       - Pause → stopSimulation()
       - Step → stopSimulation() then engine.nextGeneration() + renderer.render()
       - Reset → resetGrid()

    9. Set initial button states: Play enabled, Pause disabled.

    Do NOT change the existing GameEngine or CanvasRenderer classes.
    Do NOT add any external libraries.
  </action>
  <verify>
    Open index.html in a browser (or use a simple HTTP server). Verify:
    - Play button starts the simulation (blinker oscillates continuously)
    - Pause button stops the simulation
    - Step button advances one generation when paused
    - Reset button clears the grid and stops simulation
    - Buttons visually enable/disable appropriately
  </verify>
  <done>
    All four buttons exist, are styled, and function correctly.
    Play starts continuous generation advancement.
    Pause stops it.
    Step advances one generation and ensures paused state.
    Reset clears grid and stops simulation.
    Button states (enabled/disabled) reflect simulation state.
  </done>
</task>

<task type="auto">
  <name>Task 2: Add speed control and click-to-toggle cell interaction</name>
  <files>index.html</files>
  <action>
    Update index.html to add speed selector and canvas click-to-toggle.

    1. Add a speed selector to the control bar:
       - HTML `<select id="speedSelect">` with three `<option>` values:
         - "slow"   → label "Slow"   (200ms between generations)
         - "normal" → label "Normal" (100ms between generations, default selected)
         - "fast"   → label "Fast"   (50ms between generations)
       - Style the select to match dark theme (dark background, light text, border)

    2. Add speed state to the game loop:
       - `speedMap` object: { slow: 200, normal: 100, fast: 50 }
       - `currentSpeed` initialized to "normal"
       - `speedInterval` derived from speedMap[currentSpeed]
       - On speed select change, update `currentSpeed` and `speedInterval`
       - If simulation is running, new speed takes effect immediately (no restart needed)

    3. Implement canvas click-to-toggle:
       - Add click event listener to canvas element
       - Only process clicks when `isRunning === false` (paused)
       - Compute grid coordinates from click:
         - `rect = canvas.getBoundingClientRect()`
         - `x = Math.floor((event.clientX - rect.left) / cellSize)`
         - `y = Math.floor((event.clientY - rect.top) / cellSize)`
       - Validate x, y are within grid bounds (0 <= x < cols, 0 <= y < rows)
       - Toggle cell: if alive set to dead, if dead set to alive
       - Call `renderer.render()` to show updated state

    4. Add visual feedback:
       - When hovering over canvas while paused, show a subtle cursor change
         (CSS: `canvas { cursor: crosshair; }` when paused)
       - Since CSS alone can't track paused state, set cursor dynamically:
         - In startSimulation: `canvas.style.cursor = 'default'`
         - In stopSimulation: `canvas.style.cursor = 'crosshair'`

    5. Ensure the initial seed (blinker) still appears on first load.

    Do NOT change existing GameEngine or CanvasRenderer classes.
    Do NOT add external libraries.
  </action>
  <verify>
    Open index.html in a browser. Verify:
    - Speed selector shows Slow/Normal/Fast options
    - Changing speed while running visibly changes simulation speed
    - Clicking a dead cell while paused makes it alive (green)
    - Clicking an alive cell while paused makes it dead (black)
    - Clicking while running does nothing (or is ignored)
    - Canvas cursor is crosshair when paused, default when running
  </verify>
  <done>
    Speed selector exists with 3 options and affects generation interval.
    Clicking canvas while paused toggles cell state.
    Clicking canvas while running is ignored.
    Canvas cursor reflects pause/run state.
    All existing functionality (Play, Pause, Step, Reset) still works.
  </done>
</task>

</tasks>

<verification>
  1. Open index.html in a browser.
  2. Verify blinker seed is visible on load.
  3. Click Play — simulation runs, blinker oscillates.
  4. Click Pause — simulation stops at current generation.
  5. Click Step — advances exactly one generation.
  6. Change speed to Fast while running — simulation speeds up.
  7. Change speed to Slow — simulation slows down.
  8. Click Pause, then click a dead cell — cell turns green.
  9. Click the same cell — cell turns black.
  10. Click Play — cell editing disabled, simulation resumes.
  11. Click Reset — grid clears, simulation stops.
  12. Click Step on empty grid — nothing happens (no crash).
  13. Click a cell on empty grid — cell turns green.
  14. Click Play — single cell dies (correct, no neighbors).
</verification>

<success_criteria>
  - All controls (Play, Pause, Step, Reset, Speed) are present and functional
  - Simulation runs continuously at selected speed
  - Cell toggle works only when paused
  - Reset clears grid and stops simulation
  - No JavaScript errors in browser console
  - Existing Phase 1 functionality (grid rendering, Conway rules, Step) preserved
</success_criteria>

<output>
  After completion, create `.planning/phases/02-ui-controls/02-SUMMARY.md`
  documenting what was implemented and any deviations from plan.
</output>
