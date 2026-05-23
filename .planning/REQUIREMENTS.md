# Requirements: Conway's Game of Life Web Application

## Functional Requirements

### FR-1: Grid Rendering
- The game displays a 2D grid of square cells on an HTML5 Canvas
- Grid size: 80 columns × 60 rows (configurable)
- Cell size: 10 pixels (configurable)
- Alive cells are rendered in a distinct color from dead cells
- Grid lines are optionally visible

### FR-2: Conway's Rules
- Any live cell with fewer than two live neighbours dies (underpopulation)
- Any live cell with two or three live neighbours lives on
- Any live cell with more than three live neighbours dies (overpopulation)
- Any dead cell with exactly three live neighbours becomes alive (reproduction)
- The simulation advances generation by generation

### FR-3: Playback Controls
- Play: start continuous simulation
- Pause: stop continuous simulation
- Step: advance exactly one generation
- Reset: clear the grid to all dead cells
- Speed control: at least 3 levels (e.g., 2 FPS, 10 FPS, 30 FPS)

### FR-4: Grid Interaction
- Clicking a cell toggles its alive/dead state
- Interaction works while simulation is paused
- Interaction is disabled during continuous play to avoid race conditions

### FR-5: Deployment
- Application is served as static files via nginx
- nginx runs on Ubuntu VM (Multipass)
- Application is accessible at the VM's IP address on port 80
- nginx configuration is version-controlled and reproducible

## Non-Functional Requirements

### NFR-1: Performance
- Canvas renders at target frame rate without dropped frames
- Grid update logic completes within one frame interval at max speed

### NFR-2: Compatibility
- Works in Chrome, Firefox, Safari, and Edge (last 2 versions)
- No external CDN dependencies — all assets served locally

### NFR-3: Maintainability
- Single HTML file with embedded CSS and JavaScript for Phase 1
- Clean separation of concerns: game logic, rendering, UI controls
- Code is commented and structured for future extension

## Out of Scope
- Save/load grid patterns
- Predefined pattern library (glider, Gosper gun, etc.)
- Mobile/touch-specific optimizations
- Multiplayer or server-side simulation
- Sound effects
