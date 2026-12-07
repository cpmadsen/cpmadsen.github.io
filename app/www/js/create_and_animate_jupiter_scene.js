document.addEventListener('DOMContentLoaded', function() {
  const container = document.getElementById('globe-container');
  const labelsLayer = document.getElementById('labels-layer');

  // 1. Scene, Camera, Renderer
  const scene = new THREE.Scene();
  const camera = new THREE.PerspectiveCamera(45, window.innerWidth / window.innerHeight, 0.1, 1000);
  camera.position.set(0, 0.8, 4.2);
  camera.lookAt(0, 0, 0);

  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
  renderer.setSize(window.innerWidth, window.innerHeight);
  container.appendChild(renderer.domElement);

  // 2. Jupiter
  const jup_radius = 0.65;
  const jup_geometry = new THREE.SphereGeometry(jup_radius, 48, 48);
  const jup_texture = new THREE.TextureLoader().load('jupiter_texture.png');
  const jup_material = new THREE.MeshLambertMaterial({ map: jup_texture });
  const jup_sphere = new THREE.Mesh(jup_geometry, jup_material);
  scene.add(jup_sphere);
  jup_sphere.position.set(0.0, 1.0, 0.0);

  // 3. Soft Lighting
  scene.add(new THREE.AmbientLight(0xffffff, 0.25));
  const dirLight = new THREE.DirectionalLight(0xffffff, 0.85);
  dirLight.position.set(5, 4, 5);
  scene.add(dirLight);

  // 3b. Twinkling Background Starfield
  const starCount = 600;
  const starGeometry = new THREE.Geometry();
  const starData = [];

  for (let i = 0; i < starCount; i++) {
    const radius = 25 + Math.random() * 35;
    const theta = Math.random() * Math.PI * 2;
    const phi = Math.acos(2 * Math.random() - 1);

    const star = new THREE.Vector3(
      radius * Math.sin(phi) * Math.cos(theta),
      radius * Math.sin(phi) * Math.sin(theta),
      radius * Math.cos(phi)
    );
    starGeometry.vertices.push(star);

    const baseBrightness = 0.55 + Math.random() * 0.45;
    const color = new THREE.Color().setHSL(
      0.38 + Math.random() * 0.25,
      Math.random() * 0.25,
      baseBrightness
    );
    starGeometry.colors.push(color);

    starData.push({
      baseColor: color.clone(),
      speed: 1.5 + Math.random() * 3.5,
      phase: Math.random() * Math.PI * 2
    });
  }

  const starMaterial = new THREE.PointsMaterial({
    size: 0.22,
    vertexColors: THREE.VertexColors,
    transparent: true,
    opacity: 0.9,
    sizeAttenuation: true
  });

  const starField = new THREE.Points(starGeometry, starMaterial);
  scene.add(starField);

  // 4. Orbit Group & Four Interactive Moons
  const orbitGroup = new THREE.Group();
  scene.add(orbitGroup);
  orbitGroup.position.set(0.0, 1.0, 0.0);

  // Base angles aligned with the 4 scroll zones (12.5%, 37.5%, 62.5%, 87.5%)
  // so scrolling into each card naturally brings its moon to the front (+Z)
  const moonConfigs = [
    { id: 'pt1', name: 'About Me',     angle: -Math.PI * 0.25, distance: 0.90, radius: 0.09, tiltZ: 0.25,  tiltX: 0.10, color: 0xffb703 },
    { id: 'pt2', name: 'Example Workflow',  angle: -Math.PI * 0.75, distance: 1.35, radius: 0.12, tiltZ: -0.45, tiltX: 0.20, color: 0x8ecae6 },
    { id: 'pt3', name: 'Portfolio I', angle: -Math.PI * 1.25, distance: 1.50, radius: 0.14, tiltZ: 0.35,  tiltX: -0.25, color: 0xcdb4db },
    { id: 'pt4', name: 'Portfolio II',angle: -Math.PI * 1.75, distance: 1.30, radius: 0.13, tiltZ: -0.15, tiltX: -0.15, color: 0x90be6d }
  ];

  const moonTexture = new THREE.TextureLoader().load('moon_tex.jpg');
  const moonMeshes = [];
  const moonItems = [];

  moonConfigs.forEach(cfg => {
    const subGroup = new THREE.Group();
    subGroup.rotation.order = 'ZXY';
    subGroup.rotation.z = cfg.tiltZ;
    subGroup.rotation.x = cfg.tiltX;
    subGroup.rotation.y = cfg.angle;
    orbitGroup.add(subGroup);

    const geom = new THREE.SphereGeometry(cfg.radius, 32, 32);
    const mat = new THREE.MeshLambertMaterial({ map: moonTexture, color: cfg.color });
    const mesh = new THREE.Mesh(geom, mat);
    mesh.position.set(0, 0, cfg.distance);
    mesh.userData = { id: cfg.id, name: cfg.name, baseAngle: cfg.angle };

    const outlineGeom = new THREE.SphereGeometry(cfg.radius * 1.08, 32, 32);
    const outlineMat = new THREE.MeshBasicMaterial({
      color: 0xff2a2a,
      side: THREE.BackSide,
      transparent: true,
      opacity: 0.9
    });
    const outlineMesh = new THREE.Mesh(outlineGeom, outlineMat);
    outlineMesh.visible = false;
    mesh.add(outlineMesh);

    const callout = document.createElement('div');
    callout.className = 'moon-callout';
    callout.textContent = cfg.name;
    labelsLayer.appendChild(callout);

    subGroup.add(mesh);
    moonMeshes.push(mesh);
    moonItems.push({ subGroup, mesh, outlineMesh, callout, id: cfg.id, baseAngle: cfg.angle });
  });

  // 5. Scroll-Driven Card Scaling, Sequential Line Blips & Orbit Sync
  let targetOrbitY = 0;
  let dismissedZone = null; // Tracks if user clicked 'X' on the current scroll zone
  let navTargetId = null;   // Suppresses intermediate cards during programmatic smooth scrolls
  let navTargetY = null;    // Destination scrollY in pixels
  let navSafetyTimer = null;

  const cardZones = [
    { id: 'pt1', rampIn: 0,  fullStart: 5,  fullEnd: 20, rampOut: 25, targetScroll: 14 },
    { id: 'pt2', rampIn: 25, fullStart: 30, fullEnd: 45, rampOut: 50, targetScroll: 39 },
    { id: 'pt3', rampIn: 50, fullStart: 55, fullEnd: 70, rampOut: 75, targetScroll: 64 },
    { id: 'pt4', rampIn: 75, fullStart: 80, fullEnd: 95, rampOut: 100, targetScroll: 89 }
  ];

  // Clear the lock immediately if the user manually scrolls with mouse wheel or touch
  function cancelNavLock() {
    navTargetId = null;
    navTargetY = null;
    if (navSafetyTimer) clearTimeout(navSafetyTimer);
  }
  window.addEventListener('wheel', cancelNavLock, { passive: true });
  window.addEventListener('touchstart', cancelNavLock, { passive: true });

  function updateHUDAndOrbit() {
    const maxScroll = document.documentElement.scrollHeight - window.innerHeight;
    const scrollFraction = maxScroll > 0 ? Math.max(0, Math.min(1, window.scrollY / maxScroll)) : 0;
    const scrollPct = scrollFraction * 100;

    // Rotate moons full 360 degrees across page scroll (keeps the fly-by orbit animation)
    targetOrbitY = scrollFraction * Math.PI * 2;

    // Release the navigation lock once we arrive within 15px of the destination
    if (navTargetId !== null && navTargetY !== null) {
      if (Math.abs(window.scrollY - navTargetY) < 15) {
        cancelNavLock();
      }
    }

    let activeNavId = null;

    cardZones.forEach(zone => {
      const card = document.getElementById('hud-card-' + zone.id);
      if (!card) return;

      // Reset dismissal if the user scrolls outside this zone
      if (scrollPct < zone.rampIn || scrollPct > zone.rampOut) {
        if (dismissedZone === zone.id) dismissedZone = null;
      }

      // If a child bslib maxcard is currently expanded, clear inline transform so it can fill the screen
            if (card.querySelector('.bslib-full-screen')) {
              card.style.opacity = '1';
              card.style.transform = 'none';
              card.classList.add('is-interactive');
              activeNavId = zone.id;
              return;
            }
      // Skip rendering intermediate cards while flying to a clicked destination
      if (navTargetId !== null && navTargetId !== zone.id) {
        card.style.opacity = '0';
        card.style.transform = 'translate(-50%, -50%) scale(0)';
        card.classList.remove('is-interactive');
        return;
      }

      // If fullscreen is toggled, keep fully visible
      if (card.classList.contains('is-fullscreen')) {
        card.style.opacity = 1;
        card.classList.add('is-interactive');
        card.querySelectorAll('.sci-fi-line').forEach(line => line.classList.add('is-blipped'));
        activeNavId = zone.id;
        return;
      }

      // Compute card scale & opacity based on scroll margins
      let scale = 0;
      let opacity = 0;

      if (dismissedZone !== zone.id && scrollPct >= zone.rampIn && scrollPct <= zone.rampOut) {
        activeNavId = zone.id;

        if (scrollPct < zone.fullStart) {
          const t = (scrollPct - zone.rampIn) / (zone.fullStart - zone.rampIn);
          scale = t;
          opacity = t;
        } else if (scrollPct <= zone.fullEnd) {
          scale = 1;
          opacity = 1;
        } else {
          const t = 1 - (scrollPct - zone.fullEnd) / (zone.rampOut - zone.fullEnd);
          scale = t;
          opacity = t;
        }
      }

      card.style.opacity = opacity.toFixed(3);
      card.style.transform = `translate(-50%, -50%) scale(${scale.toFixed(3)})`;
      card.classList.toggle('is-interactive', scale > 0.85);

      // Reveal individual .sci-fi-line elements sequentially inside [fullStart, fullEnd]
      const lines = card.querySelectorAll('.sci-fi-line');
      if (lines.length > 0) {
        if (scrollPct < zone.fullStart || dismissedZone === zone.id) {
          lines.forEach(line => line.classList.remove('is-blipped'));
        } else {
          const revealSpan = (zone.fullEnd - zone.fullStart) * 0.75;
          const progress = Math.max(0, Math.min(1, (scrollPct - zone.fullStart) / revealSpan));
          const visibleCount = Math.floor(progress * (lines.length + 0.99));

          lines.forEach((line, idx) => {
            line.classList.toggle('is-blipped', idx < visibleCount);
          });
        }
      }
    });

    // Keep the clicked navbar tab highlighted immediately while scrolling
    const highlightedId = navTargetId || activeNavId;
    if (highlightedId) {
      document.querySelectorAll('#main_nav .nav-link').forEach(link => {
        const isMatch = link.getAttribute('data-value') === highlightedId;
        link.classList.toggle('active', isMatch);
      });
    }
  }

  // Smoothly scroll to a zone's reveal plateau while skipping intermediate cards
  function navigateToZone(id) {
    dismissedZone = null;
    document.querySelectorAll('.sci-fi-card.is-fullscreen').forEach(c => c.classList.remove('is-fullscreen'));

    const zone = cardZones.find(z => z.id === id);
    if (!zone) return;

    const maxScroll = document.documentElement.scrollHeight - window.innerHeight;
    const targetY = (zone.targetScroll / 100) * maxScroll;

    // Activate navigation lock before starting the smooth scroll
    navTargetId = id;
    navTargetY = targetY;

    // Safety fallback in case the browser finishes or interrupts smooth scrolling early
    if (navSafetyTimer) clearTimeout(navSafetyTimer);
    navSafetyTimer = setTimeout(cancelNavLock, 1500);

    // Immediately hide non-target cards before the first scroll frame fires
    updateHUDAndOrbit();

    window.scrollTo({
      top: targetY,
      behavior: 'smooth'
    });

    if (window.Shiny) {
      Shiny.setInputValue('selected_landmark', id, { priority: 'event' });
    }
  }

  // Hook up horizontal bslib navbar clicks
  document.querySelectorAll('#main_nav .nav-link').forEach(link => {
    link.addEventListener('click', function(e) {
      e.preventDefault();
      const targetId = this.getAttribute('data-value');
      if (targetId) navigateToZone(targetId);
    });
  });

  // Hook up Card Close ('X') and Fullscreen ('???') buttons
  document.querySelectorAll('.sci-fi-card').forEach(card => {
    const id = card.dataset.id;

    card.querySelector('.hud-close-btn').addEventListener('click', function(e) {
      e.stopPropagation();
      card.classList.remove('is-fullscreen');

dismissedZone = id;
updateHUDAndOrbit();
});
card.querySelector('.hud-fullscreen-btn').addEventListener('click', function(e) {
e.stopPropagation();
card.classList.toggle('is-fullscreen');
updateHUDAndOrbit();
// Trigger window resize so Plotly charts expand cleanly into fullscreen
window.dispatchEvent(new Event('resize'));
});
});
window.addEventListener('scroll', updateHUDAndOrbit);
updateHUDAndOrbit(); // Initial state on page load
// 6. Raycaster for Hover & Click directly on 3D Moons
const raycaster = new THREE.Raycaster();
const mouse = new THREE.Vector2(-999, -999);
let hoveredMoon = null;
window.addEventListener('mousemove', function(event) {
mouse.x = (event.clientX / window.innerWidth) * 2 - 1;
mouse.y = -(event.clientY / window.innerHeight) * 2 + 1;
});
window.addEventListener('click', function(event) {
if (event.target.closest('.sci-fi-card') || event.target.closest('.navbar')) return;
if (hoveredMoon) {
navigateToZone(hoveredMoon.userData.id);
}
});
const worldPos = new THREE.Vector3();
const occlusionRay = new THREE.Raycaster();
const rayDir = new THREE.Vector3();
function updateHoverAndLabels() {
raycaster.setFromCamera(mouse, camera);
const intersects = raycaster.intersectObjects(moonMeshes, false);
hoveredMoon = intersects.length > 0 ? intersects[0].object : null;
document.body.style.cursor = hoveredMoon ? 'pointer' : 'default';
moonItems.forEach(item => {
const isHovered = (hoveredMoon === item.mesh);
item.outlineMesh.visible = isHovered;
item.mesh.getWorldPosition(worldPos);
rayDir.subVectors(worldPos, camera.position);
const distToMoon = rayDir.length();
rayDir.normalize();
occlusionRay.set(camera.position, rayDir);
const jupHits = occlusionRay.intersectObject(jup_sphere, false);
const isBehindJupiter = (jupHits.length > 0 && jupHits[0].distance < distToMoon);
if (isBehindJupiter) {
item.callout.classList.remove('is-visible', 'is-hovered');
} else {
const projected = worldPos.clone().project(camera);
const x = (projected.x * 0.5 + 0.5) * window.innerWidth;
const y = (-(projected.y * 0.5) + 0.5) * window.innerHeight;
item.callout.style.transform = 'translate(' + (x + 18) + 'px, ' + (y - 12) + 'px)';
item.callout.classList.add('is-visible');
item.callout.classList.toggle('is-hovered', isHovered);
}
});
}
// 7. Render Loop
const clock = new THREE.Clock();
function animate() {
requestAnimationFrame(animate);
const delta = clock.getDelta();
const elapsed = clock.getElapsedTime();
for (let i = 0; i < starCount; i++) {
const data = starData[i];
const twinkle = 0.65 + 0.35 * Math.sin(elapsed * data.speed + data.phase);
starGeometry.colors[i].copy(data.baseColor).multiplyScalar(twinkle);
}
starGeometry.colorsNeedUpdate = true;
starField.rotation.y += 0.008 * delta;
jup_sphere.rotation.y += 0.12 * delta;
moonItems.forEach(item => {
const targetY = item.baseAngle + targetOrbitY;
const remaining = targetY - item.subGroup.rotation.y;
if (Math.abs(remaining) < 0.0005) {
item.subGroup.rotation.y = targetY;
} else {
item.subGroup.rotation.y += remaining * 0.15;
}
item.mesh.rotation.y += 0.25 * delta;
});
updateHoverAndLabels();
renderer.render(scene, camera);
}
animate();
window.addEventListener('resize', function() {
camera.aspect = window.innerWidth / window.innerHeight;
camera.updateProjectionMatrix();
renderer.setSize(window.innerWidth, window.innerHeight);
});
});
// Send throttled scroll percentage to R Shiny server
let scrollTimeout;
$(window).on('scroll', function() {
clearTimeout(scrollTimeout);
scrollTimeout = setTimeout(function() {
let scrollTop = $(window).scrollTop();
let docHeight = $(document).height();
let winHeight = $(window).height();
let scrollableHeight = docHeight - winHeight;
let scrollPercent = scrollableHeight > 0
? Math.round((scrollTop / scrollableHeight) * 100)
: 0;
scrollPercent = Math.min(100, Math.max(0, scrollPercent));
Shiny.setInputValue('scroll_pct', scrollPercent);
}, 50);
});

//document.addEventListener("bslib.card", function(event) {
//  const card = event.target;
//  if (event.detail.fullScreen) {
//    card._originalParent = card.parentNode;
//    card._nextSibling = card.nextSibling;
//    document.body.appendChild(card);
//  } else if (card._originalParent) {
//    card._originalParent.insertBefore(card, card._nextSibling);
//  }
//});