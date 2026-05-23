---
phase: 06-infinite-field
plan: 01
type: execute
wave: 1
depends_on: []
files_modified: [index.html]
autonomous: true

must_haves:
  truths:
    - Grid is virtually infinite (toroidal wrapping already handles edges)
    - Zoom in/out with +/- keys or buttons
    - Current scale (80x60 at 10px) is the maximum zoom level
    - Zooming out shows more cells at smaller size
    - Pan with arrow keys or WASD when zoomed out
    - Cell size adjusts dynamically: 10px (max), 5px, 2px, 1px
    - Grid lines toggle based on zoom level (hidden at small scales)
    - Click-to-toggle works at all zoom levels
  artifacts:
    - Zoom controls (+/- buttons, keyboard shortcuts)
    - Pan controls (arrow keys/WASD)
    - Dynamic cell rendering based on zoom level
    - Viewport tracking (offsetX, offsetY)
    - Scale indicator showing current zoom level
  key_links:
    - Zoom level affects cellSize and visible grid area
    - Pan offset shifts the visible viewport
    - Game logic runs on full grid, rendering shows subset
    - Click coordinates map correctly through zoom/pan transforms
---

<objective>
Add infinite field support with zoom and pan controls. The current 80x60 grid at 10px cell size becomes the maximum zoom level. Users can zoom out to see more cells and pan around the virtual infinite space.

Purpose: Allow exploration of large patterns and infinite space simulation.
Output: Updated index.html with zoom, pan, and dynamic rendering.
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
  <name>Task 1: Add zoom and pan state management</name>
  <files>index.html</files>
  <action>
Add zoom and pan state variables to the App Initialization:

1. Zoom levels array: [10, 5, 2, 1] (cell sizes in pixels)
   - Level 0: 10px (current, max zoom) — shows 80x60 cells
   - Level 1: 5px — shows 160x120 cells
   - Level 2: 2px — shows 400x300 cells
   - Level 3: 1px — shows 800x600 cells

2. State variables:
   - zoomLevel (0-3)
   - offsetX, offsetY (pan offset in cells)
   - cellSize (derived from zoomLevel)

3. Add zoom in/out buttons to controls
4. Add keyboard shortcuts: +/- for zoom, arrow keys/WASD for pan
5. Add scale indicator showing current zoom percentage

Update CanvasRenderer to accept zoom and offset parameters.
  </action>
  <verify>
    - Zoom buttons exist in UI
    - Keyboard shortcuts registered
    - Scale indicator shows correct zoom level
  </verify>
  <done>Zoom/pan state management and UI controls implemented.</done>
</task>

<task type="auto">
  <name>Task 2: Implement dynamic rendering with zoom and pan</name>
  <files>index.html</files>
  <action>
Update CanvasRenderer to support zoom and pan:

1. Modify render() to:
   - Calculate visible cell range based on offset and cellSize
   - Only render cells within viewport
   - Skip grid lines when cellSize < 3px

2. Modify drawCells() to:
   - Iterate only visible cells (from offsetX to offsetX + visibleCols)
   - Use cellSize for rectangle dimensions
   - Handle edge cases (partial cells at viewport edges)

3. Modify drawGrid() to:
   - Draw grid lines only when cellSize >= 3px
   - Account for offset in line positions

4. Ensure toroidal wrapping still works correctly with offsets
  </action>
  <verify>
    - Rendering is correct at all zoom levels
    - Grid lines hidden at small scales
    - Pan offset shifts visible area correctly
  </verify>
  <done>Dynamic rendering works at all zoom levels with pan support.</done>
</task>

<task type="auto">
  <name>Task 3: Update click handling and controls for zoom/pan</name>
  <files>index.html</files>
  <action>
Update click handling and add pan controls:

1. Canvas click handler:
   - Convert screen coordinates to grid coordinates accounting for zoom and offset
   - cellX = floor((screenX / cellSize)) + offsetX
   - cellY = floor((screenY / cellSize)) + offsetY

2. Keyboard handlers:
   - '+' / '=' keys: zoom in
   - '-' key: zoom out
   - Arrow keys / WASD: pan in corresponding direction
   - Pan step = visibleCells / 4 (quarter screen)

3. Zoom buttons:
   - Zoom In button (+)
   - Zoom Out button (-)
   - Reset View button (resets zoom and offset)

4. Update pattern placement to center on visible area, not whole grid

5. Ensure oscilloscope mode is unaffected by zoom/pan
  </action>
  <verify>
    - Click toggles correct cell at all zoom levels
    - Keyboard pan works smoothly
    - Zoom buttons functional
    - Reset View restores default state
  </verify>
  <done>Click handling and pan controls work correctly at all zoom levels.</done>
</task>

</tasks>

<verification>
- Zoom in/out with buttons and keyboard
- Pan with arrow keys and WASD
- Click toggles cells correctly at all zoom levels
- Grid lines hidden at small zoom levels
- Patterns center on visible area
- Reset View restores default state
- Oscilloscope mode unaffected
</verification>

<success_criteria>
- 4 zoom levels (10px, 5px, 2px, 1px)
- Pan in all directions
- Click works at all zoom levels
- Grid lines toggle based on zoom
- Scale indicator shows zoom level
- Keyboard shortcuts work
</success_criteria>

<output>
After completion, create `.planning/phases/06-infinite-field/06-SUMMARY.md`
</output>
