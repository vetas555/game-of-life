---
phase: 04-pattern-library
plan: 01
type: execute
wave: 1
depends_on: []
files_modified: [index.html]
autonomous: true

must_haves:
  truths:
    - User can select a classic pattern from a dropdown and see it appear centered on the grid
    - User can clear the grid to empty without resetting the whole app state
    - Each loaded pattern evolves correctly per Conway's rules
    - Patterns are defined in a clean data structure, not hardcoded inline in event handlers
  artifacts:
    - PatternLibrary class/module with coordinate definitions for all 6 patterns
    - Pattern dropdown UI in the controls bar
    - Clear Grid button separate from Reset
    - Centering logic that places pattern at grid center
  key_links:
    - PatternLibrary pattern data → GameEngine.setCell calls (must translate relative coords to absolute centered coords)
    - Dropdown change event → stop simulation + clear grid + seed pattern + render
    - Clear Grid button → stop simulation + clear all cells + render (preserves engine instance)
---

<objective>
Add a PatternLibrary module with 6 classic Game of Life patterns, a UI dropdown to select and load them centered on the grid, and a Clear Grid button. Update index.html with all changes.
</objective>

<execution_context>
@./.claude/get-shit-done/workflows/execute-plan.md
@./.claude/get-shit-done/templates/summary.md
</execution_context>

<context>
@.planning/PROJECT.md
@.planning/ROADMAP.md
@.planning/STATE.md
@index.html
</context>

<tasks>

<task type="auto">
  <name>Task 1: Create PatternLibrary module and add UI controls</name>
  <files>index.html</files>
  <action>
Add a PatternLibrary class inside the script tag, before the App Initialization section. The class must:

1. Define a static `patterns` object with these 6 entries. Each value is an array of [x, y] relative coordinate pairs (origin at top-left of pattern bounding box):

   - `glider`: [[1,0],[2,1],[0,2],[1,2],[2,2]]
   - `gosperGliderGun`: [
       [24,0],[22,1],[24,1],[12,2],[13,2],[20,2],[21,2],[34,2],[35,2],
       [11,3],[15,3],[20,3],[21,3],[34,3],[35,3],[0,4],[1,4],[10,4],[16,4],[20,4],[21,4],
       [0,5],[1,5],[10,5],[14,5],[16,5],[17,5],[22,5],[24,5],
       [10,6],[16,6],[24,6],[13,7],[15,7],[22,7],[24,7],[23,8],[24,8]
     ]
   - `pulsar`: [
       [2,0],[3,0],[4,0],[8,0],[9,0],[10,0],
       [0,2],[5,2],[7,2],[12,2],
       [0,3],[5,3],[7,3],[12,3],
       [0,4],[5,4],[7,4],[12,4],
       [2,5],[3,5],[4,5],[8,5],[9,5],[10,5],
       [2,7],[3,7],[4,7],[8,7],[9,7],[10,7],
       [0,8],[5,8],[7,8],[12,8],
       [0,9],[5,9],[7,9],[12,9],
       [0,10],[5,10],[7,10],[12,10],
       [2,12],[3,12],[4,12],[8,12],[9,12],[10,12]
     ]
   - `beacon`: [[0,0],[1,0],[0,1],[1,1],[2,2],[3,2],[2,3],[3,3]]
   - `toad`: [[1,1],[2,1],[3,1],[0,2],[1,2],[2,2]]
   - `lwss`: [[1,0],[4,0],[0,1],[0,2],[4,2],[0,3],[1,3],[2,3],[3,3]]

2. Provide a static method `getPatternNames()` that returns an array of human-readable names mapped to keys: `["Glider","Gosper Glider Gun","Pulsar","Beacon","Toad","Lightweight Spaceship (LWSS")]`.

3. Provide a static method `getCoords(name)` that returns the coordinate array for the given key.

4. Provide a static method `placePattern(engine, patternName)` that:
   - Looks up the pattern coordinates
   - Computes the pattern's width (max x + 1) and height (max y + 1)
   - Calculates center offset: `offsetX = Math.floor((engine.cols - width) / 2)`, `offsetY = Math.floor((engine.rows - height) / 2)`
   - Clears the engine grid (set all cells to 0)
   - Calls `engine.setCell(offsetX + x, offsetY + y, 1)` for each coordinate

Add UI controls in the controls div:
- A `<select id="patternSelect">` with an initial `<option value="">-- Select Pattern --</option>` followed by options populated from PatternLibrary.getPatternNames(). Place it between the Reset button and the Speed selector.
- A `<button id="clearBtn">Clear Grid</button>` placed after the pattern dropdown.

Style the new select identically to the existing speed select (it already inherits the select styles).
  </action>
  <verify>
    - Verify index.html contains PatternLibrary class with all 6 pattern definitions
    - Verify patternSelect and clearBtn elements exist in the DOM
    - Verify PatternLibrary.placePattern computes correct center offsets
  </verify>
  <done>
    PatternLibrary class exists with correct pattern data, getPatternNames, getCoords, and placePattern methods. UI has pattern dropdown and Clear Grid button.
  </done>
</task>

<task type="auto">
  <name>Task 2: Wire event handlers and remove hardcoded blinker</name>
  <files>index.html</files>
  <action>
In the App Initialization section, make these changes:

1. Remove the hardcoded `engine.seedBlinker(40, 30);` line. The grid starts empty.

2. Populate the pattern dropdown dynamically on DOMContentLoaded:
   ```js
   const patternSelect = document.getElementById('patternSelect');
   const patternNames = PatternLibrary.getPatternNames();
   const patternKeys = ['glider', 'gosperGliderGun', 'pulsar', 'beacon', 'toad', 'lwss'];
   patternNames.forEach((name, i) => {
     const opt = document.createElement('option');
     opt.value = patternKeys[i];
     opt.textContent = name;
     patternSelect.appendChild(opt);
   });
   ```

3. Add a `clearGrid()` helper function:
   ```js
   function clearGrid() {
     stopSimulation();
     for (let y = 0; y < engine.rows; y++) {
       for (let x = 0; x < engine.cols; x++) {
         engine.grid[y][x] = 0;
       }
     }
     renderer.render();
   }
   ```

4. Wire the Clear Grid button:
   ```js
   clearBtn.addEventListener('click', clearGrid);
   ```

5. Wire the pattern dropdown:
   ```js
   patternSelect.addEventListener('change', (e) => {
     const key = e.target.value;
     if (!key) return;
     stopSimulation();
     PatternLibrary.placePattern(engine, key);
     renderer.render();
     patternSelect.value = ''; // reset to placeholder
   });
   ```

6. Update the Reset button handler so it also resets the pattern dropdown to placeholder:
   ```js
   resetBtn.addEventListener('click', () => {
     resetGrid();
     patternSelect.value = '';
   });
   ```

7. Add `const clearBtn = document.getElementById('clearBtn');` alongside the other button const declarations.
  </action>
  <verify>
    - Open index.html in browser (or verify via code review)
    - Confirm no seedBlinker call remains
    - Confirm patternSelect, clearBtn event listeners are wired
    - Confirm resetBtn resets patternSelect.value
  </verify>
  <done>
    Grid starts empty. Pattern dropdown loads patterns centered on grid. Clear Grid button empties grid. Reset also resets dropdown.
  </done>
</task>

<task type="auto">
  <name>Task 3: Verify all patterns render and evolve correctly</name>
  <files>index.html</files>
  <action>
Manually verify each pattern by loading it in the browser and stepping through generations:

1. Glider: should move diagonally (down-right) one cell every 4 generations.
2. Gosper Glider Gun: should emit gliders indefinitely toward the bottom-right.
3. Pulsar: should be a period-3 oscillator (returns to same shape every 3 steps).
4. Beacon: should be a period-2 oscillator.
5. Toad: should be a period-2 oscillator.
6. LWSS: should move horizontally to the right every 4 generations.
7. Clear Grid: should empty the grid without changing button states.
8. Reset: should empty grid and reset dropdown to placeholder.

If any pattern coordinates are wrong, fix them in PatternLibrary.patterns.
  </action>
  <verify>
    - Load index.html in browser
    - Select each pattern, click Step repeatedly, observe expected behavior
    - All 6 patterns behave correctly
  </verify>
  <done>
    All 6 classic patterns load centered and evolve per Conway's rules. Clear Grid and Reset work as specified.
  </done>
</task>

</tasks>

<verification>
- PatternLibrary class exists with clean data structure for all 6 patterns
- UI has pattern dropdown and Clear Grid button
- Selecting a pattern clears grid, seeds pattern centered, stops simulation
- Clear Grid empties grid without recreating engine
- Reset empties grid and resets dropdown
- No hardcoded blinker seed remains
- All patterns verified to evolve correctly
</verification>

<success_criteria>
- index.html contains PatternLibrary with 6 pattern definitions
- Pattern dropdown loads patterns centered on 80x60 grid
- Clear Grid button works independently
- All patterns behave correctly when stepped
</success_criteria>

<output>
After completion, create `.planning/phases/04-pattern-library/04-SUMMARY.md`
</output>
