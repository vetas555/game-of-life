# Roadmap: Conway's Game of Life Web Application

## Phase 1: Core Game Engine with Canvas Rendering
**Goal:** A working Game of Life simulation running in a browser, rendered on HTML5 Canvas.

**What must be TRUE:**
- Grid renders correctly with alive/dead cells distinguishable
- Conway's rules produce correct next-generation states
- Simulation can advance one generation at a time
- Code is structured into game logic and rendering modules

**Deliverables:**
- `index.html` — single-file application with embedded CSS/JS
- Game engine module: grid state, neighbor counting, next-generation calculation
- Canvas renderer module: draw grid, draw cells
- Manual verification: step through known patterns, verify correctness

---

## Phase 2: UI/Controls (Play/Pause/Step/Reset/Speed)
**Goal:** Interactive controls for managing simulation playback.

**What must be TRUE:**
- User can start and stop continuous simulation
- User can advance one generation manually
- User can reset the grid to empty
- User can change simulation speed and see the effect
- User can click cells to toggle their state when paused

**Deliverables:**
- Control bar UI (play, pause, step, reset buttons)
- Speed selector (dropdown or buttons)
- Game loop with requestAnimationFrame and variable timestep
- Click-to-toggle cell interaction on canvas
- Event wiring between controls and game engine

---

## Phase 3: Nginx Deployment Configuration
**Goal:** Application served via nginx on Ubuntu VM, accessible by IP.

**What must be TRUE:**
- Ubuntu VM (Multipass) is provisioned with nginx
- nginx serves the application files on port 80
- Application is accessible from host browser at VM IP
- Configuration is reproducible (script or documented steps)
- nginx starts automatically on VM boot

**Deliverables:**
- nginx site configuration file
- Deployment script or documented manual steps
- Verification: load app in browser from VM IP

---

## Phase 4: Pattern Library
**Goal:** Users can load predefined classic Game of Life patterns into the grid, organized by type.

**What must be TRUE:**
- UI provides grouped dropdown by pattern type (Spaceships, Oscillators, Still Life, Methuselahs, Guns, Lissajous, Geometric)
- Selecting a pattern clears the grid and seeds the chosen pattern at center
- Patterns include 38+ figures across 7 categories
- Lissajous curves: 13 variants with different frequency ratios (1:1, 1:2, 1:3, 2:3, 3:4, 5:6, 2:1, 3:2, 3:1, 4:3, 5:4, 5:2, 5:3)
- Geometric shapes: Pentagram, Star of David, Hexagon, Octagon, Diamond, Cross
- Pattern info panel shows description
- Grid can be cleared independently of pattern loading

**Deliverables:**
- PatternLibrary module with categorized pattern definitions
- Grouped UI dropdown with optgroups
- Pattern info display
- Clear Grid button separate from Reset
- Patterns render correctly and evolve per Conway's rules

---

## Phase 5: Oscilloscope Mode
**Goal:** Users can draw parametric Lissajous curves and convert them to Game of Life patterns.

**What must be TRUE:**
- Oscilloscope Mode draws Lissajous curves parametrically with animated dot/trace
- Frequency ratio controls (A:B) adjust curve shape in real-time
- Phase shift slider controls the delta parameter
- Pause/Freeze converts current curve to Game of Life grid
- After conversion, standard Game of Life rules apply
- Mode toggle switches between Game and Oscilloscope modes

**Deliverables:**
- Oscilloscope class with parametric drawing
- Frequency A/B inputs, phase shift slider, speed control
- Trace toggle
- Freeze & Convert functionality
- Mode toggle button

---

## Phase 6: Infinite Field with Zoom/Pan
**Goal:** Users can zoom and pan across the virtual infinite grid.

**What must be TRUE:**
- Virtual grid is 800×600 cells (maximum resolution for 1px cell size)
- Viewport shows a subset of the virtual grid based on current zoom level
- 4 zoom levels: 10px (100% → 80×60 visible), 5px (200% → 160×120), 2px (500% → 400×300), 1px (1000% → 800×600)
- Zoom in/out buttons with live scale indicator showing current percentage
- Reset View button centers viewport on virtual grid
- Pan with Arrow keys and WASD at all zoom levels
- Click-to-toggle cells works correctly at all zoom levels
- Grid lines automatically hidden at small zoom levels (<3px cell size)
- Patterns center on visible viewport, not full grid
- Keyboard shortcuts: +/- zoom, arrows/WASD pan, R reset

**Deliverables:**
- GameEngine with VIRTUAL_COLS=800, VIRTUAL_ROWS=600
- CanvasRenderer with zoomLevels, zoomLevel, offsetX, offsetY state
- Viewport centered on virtual grid at all zoom levels
- zoomIn(), zoomOut(), pan(), resetView() methods
- Dynamic drawCells() rendering only visible viewport cells
- drawGrid() skipping lines at small zoom levels
- Zoom UI controls (−/+/Reset buttons, scale indicator)
- Keyboard event handlers for zoom and pan
- Updated click handler accounting for zoom and offset

---

## Completion Criteria
All six phases verified. Application runs correctly on fresh VM after following deployment steps.
