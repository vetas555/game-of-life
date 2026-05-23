# Project: Conway's Game of Life Web Application

## Vision
A browser-based implementation of Conway's Game of Life using HTML5 Canvas. The application runs in any modern browser, renders a grid of cells that evolve according to Conway's rules, and provides interactive controls for playback and grid manipulation.

## Core Goals
1. Users can view an animated grid of cells evolving by Conway's rules
2. Users can control playback (play, pause, step, reset) and simulation speed
3. Users can interact with the grid (click cells to toggle alive/dead)
4. The application is served via nginx on an Ubuntu VM and accessible in a browser

## Target Environment
- Client: Any modern web browser (Chrome, Firefox, Safari, Edge)
- Server: Ubuntu VM (Multipass) running nginx
- Rendering: HTML5 Canvas 2D context
- No external JavaScript frameworks — vanilla JS for minimal dependencies

## Success Criteria
- Grid renders at consistent frame rate without visual stutter
- All controls respond immediately to user input
- Simulation speed is adjustable (at least 3 levels: slow, normal, fast)
- Deployment is reproducible: fresh VM → nginx serving the app in under 5 minutes
- Application works correctly after VM reboot without manual intervention
