---
phase: 05-oscilloscope
plan: 01
type: execute
wave: 1
depends_on: []
files_modified: [index.html]
autonomous: true

must_haves:
  truths:
    - User can switch to "Oscilloscope Mode" to view Lissajous curves
    - Lissajous curves are drawn parametrically with animated dot/trace
    - Frequency ratio controls (A:B) adjust the curve shape in real-time
    - Phase shift control adjusts the delta parameter
    - Pause button freezes the animation and converts current curve to Game of Life grid
    - After conversion, standard Game of Life rules apply (play/step/reset)
    - User can switch back to normal mode
  artifacts:
    - Oscilloscope mode UI with parametric drawing
    - Frequency ratio selector (A:B)
    - Phase shift slider
    - Animation speed control
    - Pause-to-convert functionality
    - Mode toggle button
  key_links:
    - Parametric equations: x = A*sin(a*t + delta), y = B*sin(b*t)
    - Pause converts drawn pixels to Game of Life cells
    - Conversion uses threshold: pixels near curve become alive cells
---

<objective>
Build an Oscilloscope Mode that draws Lissajous curves parametrically with real-time controls for frequency ratio and phase shift. When paused, the current curve is converted to a Game of Life pattern and can evolve using Conway's rules.

Purpose: Educational visualization combining parametric mathematics with cellular automata.
Output: Updated index.html with mode toggle, oscilloscope canvas, and conversion logic.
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
  <name>Task 1: Add mode toggle and oscilloscope UI</name>
  <files>index.html</files>
  <action>
Add to index.html:

1. A "Mode Toggle" button that switches between "Game Mode" and "Oscilloscope Mode"
2. In Oscilloscope Mode, show:
   - A canvas overlay or separate drawing area for the Lissajous curve
   - Frequency A input (range 1-10, default 3)
   - Frequency B input (range 1-10, default 4)
   - Phase shift slider (range 0-360 degrees, default 0)
   - Animation speed slider
   - A "Trace" toggle (show full curve vs moving dot)
   - "Freeze & Convert" button (converts current curve to Life grid)

3. Hide Game of Life controls in Oscilloscope Mode, show Oscilloscope controls
4. Hide Oscilloscope controls in Game Mode, show Game of Life controls

Use CSS to smoothly transition between modes.
  </action>
  <verify>
    - Mode toggle switches between two UI states
    - Oscilloscope controls visible in Oscilloscope Mode
    - Game controls visible in Game Mode
  </verify>
  <done>Mode toggle works, both UIs are mutually exclusive and functional.</done>
</task>

<task type="auto">
  <name>Task 2: Implement parametric Lissajous drawing</name>
  <files>index.html</files>
  <action>
Implement Lissajous drawing in Oscilloscope Mode:

1. Use parametric equations:
   x = centerX + amplitude * sin(freqA * t + phase)
   y = centerY + amplitude * sin(freqB * t)

2. Animation loop:
   - Increment t over time
   - Draw point at (x, y) with bright color (#00ff88)
   - Optionally draw trail/curve history

3. Controls:
   - freqA and freqB inputs update the curve shape
   - phase slider updates phase shift (in radians)
   - speed slider controls animation speed
   - trace toggle: if ON, keep all points; if OFF, only show current point

4. Grid overlay: draw faint grid lines on oscilloscope canvas

5. Use requestAnimationFrame for smooth animation
  </action>
  <verify>
    - Lissajous curve draws correctly for various A:B ratios
    - Phase shift changes the curve shape
    - Animation is smooth
    - Trace mode shows full curve, dot mode shows only current position
  </verify>
  <done>Lissajous curves draw parametrically with all controls working.</done>
</task>

<task type="auto">
  <name>Task 3: Implement freeze and convert to Game of Life</name>
  <files>index.html</files>
  <action>
Implement the conversion from oscilloscope drawing to Game of Life grid:

1. "Freeze & Convert" button:
   - Stops the oscilloscope animation
   - Maps drawn pixels to Game of Life grid cells
   - For each drawn point (x, y), calculate grid cell: cellX = floor(x / cellSize), cellY = floor(y / cellSize)
   - Set corresponding cell to alive (1)
   - Switch to Game Mode
   - Render the grid with the converted pattern

2. Threshold logic:
   - If multiple points map to same cell, still just alive (1)
   - Optional: add neighbors for thicker curves (dilate by 1 cell)

3. After conversion:
   - Standard Game of Life controls work (play, step, pause, reset)
   - The Lissajous pattern evolves per Conway's rules

4. Add a "Back to Oscilloscope" button in Game Mode to return
  </action>
  <verify>
    - Freeze & Convert stops animation and creates Game of Life pattern
    - Converted pattern is visible on grid
    - Game of Life rules work on converted pattern
    - Can switch back to Oscilloscope Mode
  </verify>
  <done>Conversion works, pattern evolves correctly, mode switching is seamless.</done>
</task>

</tasks>

<verification>
- Toggle between Game Mode and Oscilloscope Mode
- Draw various Lissajous curves (1:1, 1:2, 2:3, 3:4, 5:6, etc.)
- Adjust phase shift and see curve change
- Freeze & Convert creates valid Game of Life pattern
- Converted pattern evolves correctly
- Can switch back and forth between modes
</verification>

<success_criteria>
- Oscilloscope Mode draws parametric Lissajous curves
- Real-time controls for frequency ratio and phase shift
- Freeze & Convert transforms curve to Game of Life grid
- Converted pattern evolves per Conway's rules
- Mode toggle is smooth and intuitive
</success_criteria>

<output>
After completion, create `.planning/phases/05-oscilloscope/05-SUMMARY.md`
</output>
