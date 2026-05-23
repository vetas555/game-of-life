---
phase: 03-nginx-deploy
plan: 01
type: execute
wave: 1
depends_on: []
files_modified:
  - scripts/deploy.sh
  - .planning/phases/03-nginx-deploy/03-SUMMARY.md
autonomous: true

must_haves:
  truths:
    - User can open a browser and view the Game of Life app at the VM IP address
    - Page loads index.html served by nginx on port 80
    - VM reboot does not break access; nginx is running after restart
    - Deployment from a fresh VM takes under 5 minutes by running one script
  artifacts:
    - /var/www/game-of-life/index.html on the VM
    - /etc/nginx/sites-available/game-of-life on the VM
    - /etc/nginx/sites-enabled/game-of-life on the VM
    - scripts/deploy.sh in the project repo
  key_links:
    - nginx site config root directive → /var/www/game-of-life
    - sites-enabled symlink → sites-available config
    - default site removed/disabled so port 80 is not shadowed
    - systemd enabled nginx.service → starts on boot
---

<objective>
Deploy the Game of Life application to the Multipass Ubuntu VM (docker-vm) by installing nginx, configuring it to serve index.html as static files on port 80, ensuring nginx starts on boot, and creating a reproducible deployment script.

Purpose: Make the application accessible from the host browser and ensure the setup survives VM reboots without manual intervention.
Output: A working nginx static site on the VM and a deploy.sh script that can recreate the setup on a fresh VM.
</objective>

<execution_context>
@./.claude/get-shit-done/workflows/execute-plan.md
@./.claude/get-shit-done/templates/summary.md
</execution_context>

<context>
@.planning/PROJECT.md
@.planning/ROADMAP.md
@.planning/STATE.md

VM details:
- Name: docker-vm
- OS: Ubuntu 22.04 LTS
- IP: 192.168.64.3
- nginx is NOT installed
- /var/www does not exist

Application artifact:
- ./index.html (single-file Game of Life app with embedded CSS/JS)
</context>

<tasks>

<task type="auto">
  <name>Task 1: Install nginx and prepare static site directory</name>
  <files>none (VM-side commands only)</files>
  <action>
On the docker-vm VM via multipass exec:
1. Run `sudo apt-get update` and `sudo apt-get install -y nginx`.
2. Create /var/www/game-of-life/ directory.
3. Copy the local ./index.html into /var/www/game-of-life/index.html on the VM (use multipass transfer).
4. Set ownership to www-data:www-data and permissions to 644 for the file, 755 for the directory.
5. Verify nginx binary exists and the directory contains index.html.
  </action>
  <verify>
- `multipass exec docker-vm -- which nginx` returns /usr/sbin/nginx
- `multipass exec docker-vm -- ls -la /var/www/game-of-life/index.html` shows the file owned by www-data
  </verify>
  <done>
nginx is installed, /var/www/game-of-life/index.html exists with correct ownership and permissions.
  </done>
</task>

<task type="auto">
  <name>Task 2: Configure nginx site and enable on boot</name>
  <files>none (VM-side config only)</files>
  <action>
On the docker-vm VM via multipass exec:
1. Create /etc/nginx/sites-available/game-of-life with a server block listening on port 80, root /var/www/game-of-life, index index.html, and location / serving static files.
2. Remove or disable the default site: delete /etc/nginx/sites-enabled/default if it exists.
3. Create symlink: ln -s /etc/nginx/sites-available/game-of-life /etc/nginx/sites-enabled/game-of-life
4. Run `sudo nginx -t` to validate configuration syntax.
5. Reload nginx: `sudo systemctl reload nginx` (or start if not running).
6. Enable nginx to start on boot: `sudo systemctl enable nginx`.
  </action>
  <verify>
- `multipass exec docker-vm -- sudo nginx -t` returns success
- `multipass exec docker-vm -- sudo systemctl is-enabled nginx` returns enabled
- `multipass exec docker-vm -- curl -s -o /dev/null -w "%{http_code}" http://localhost/` returns 200
  </verify>
  <done>
nginx serves the Game of Life app on port 80, default site is disabled, configuration is valid, and nginx is enabled to start on boot.
  </done>
</task>

<task type="auto">
  <name>Task 3: Create deployment script and verify end-to-end</name>
  <files>scripts/deploy.sh</files>
  <action>
1. Create scripts/deploy.sh in the project repo that automates Tasks 1 and 2. The script must:
   - Detect if it is running inside the VM or on the host (use hostname or uname checks).
   - If on host: use multipass exec and multipass transfer to perform remote setup.
   - If inside VM: run commands directly.
   - Install nginx, create /var/www/game-of-life, copy index.html, set permissions, write site config, disable default, enable site, test config, reload nginx, enable on boot.
   - Print clear status messages for each step.
2. Make the script executable: chmod +x scripts/deploy.sh
3. Run the script from the host to verify idempotency (running twice should not fail).
4. From the host, run `curl -s http://192.168.64.3/` and verify it returns HTML containing "Conway" or "Game of Life".
5. Create .planning/phases/03-nginx-deploy/03-SUMMARY.md documenting what was done and how to verify.
  </action>
  <verify>
- `curl -s http://192.168.64.3/ | grep -i "game of life"` returns a match
- Running scripts/deploy.sh a second time completes without errors
- .planning/phases/03-nginx-deploy/03-SUMMARY.md exists
  </verify>
  <done>
Deployment script is created, executable, idempotent, and verified. The app is accessible at http://192.168.64.3/ from the host.
  </done>
</task>

</tasks>

<verification>
- Host browser (or curl) can load http://192.168.64.3/ and see the Game of Life app
- VM reboot: `multipass restart docker-vm` then re-test curl returns 200 and app HTML
- scripts/deploy.sh exists, is executable, and can be run to recreate the setup
</verification>

<success_criteria>
- nginx installed on docker-vm
- Static site /var/www/game-of-life/index.html served on port 80
- Default nginx site disabled
- nginx enabled to start on boot
- Deployment script scripts/deploy.sh is executable and idempotent
- App accessible from host at VM IP after deployment and after VM reboot
</success_criteria>

<output>
After completion, create `.planning/phases/03-nginx-deploy/03-SUMMARY.md`
</output>
