document.addEventListener('DOMContentLoaded', function() {
      const container = document.getElementById('globe-container');
      const labelsLayer = document.getElementById('labels-layer');
      
      // 1. Scene, Camera, Renderer
      const scene = new THREE.Scene();
      const camera = new THREE.PerspectiveCamera(45, window.innerWidth / window.innerHeight, 0.1, 1000);
      camera.position.set(0, 0.8, 4.2); // Slight elevation to clearly see all 4 orbiting moons
      camera.lookAt(0, 0, 0);
      
      const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
      renderer.setSize(window.innerWidth, window.innerHeight);
      container.appendChild(renderer.domElement);
      
      // 2. Jupiter (Independent slow spin)
      const jup_radius = 0.65;
      const jup_geometry = new THREE.SphereGeometry(jup_radius, 48, 48);
      const jup_texture = new THREE.TextureLoader().load('jupiter_texture.png');
      const jup_material = new THREE.MeshLambertMaterial({ map: jup_texture });
      const jup_sphere = new THREE.Mesh(jup_geometry, jup_material);
      scene.add(jup_sphere);
      jup_sphere.position.set(0.0, 1.0, 0.0)
      
      // 3. Soft Lighting
      scene.add(new THREE.AmbientLight(0xffffff, 0.25));
      const dirLight = new THREE.DirectionalLight(0xffffff, 0.85);
      dirLight.position.set(5, 4, 5);
      scene.add(dirLight);

      // 3b. Twinkling Background Starfield
      const starCount = 600;
      const starGeometry = new THREE.Geometry();
      const starData = []; // Store each star's twinkle speed, phase, and base brightness

      for (let i = 0; i < starCount; i++) {
        // Random spherical distribution far behind Jupiter
        const radius = 25 + Math.random() * 35;
        const theta = Math.random() * Math.PI * 2;
        const phi = Math.acos(2 * Math.random() - 1);

        const star = new THREE.Vector3(
          radius * Math.sin(phi) * Math.cos(theta),
          radius * Math.sin(phi) * Math.sin(theta),
          radius * Math.cos(phi)
        );
        starGeometry.vertices.push(star);

        // Give each star a subtle tint (cool white, warm white, or faint blue) and twinkle timing
        const baseBrightness = 0.55 + Math.random() * 0.45;
        const color = new THREE.Color().setHSL(
          0.55 + Math.random() * 0.15, // Subtle blue-to-white hue
          Math.random() * 0.25,        // Low saturation so stars look natural
          baseBrightness
        );
        starGeometry.colors.push(color);

        starData.push({
          baseColor: color.clone(),
          speed: 1.5 + Math.random() * 3.5,     // How fast this star twinkles
          phase: Math.random() * Math.PI * 2    // Random offset so they don't pulse in unison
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
      // Stationary container centered on Jupiter
      const orbitGroup = new THREE.Group();
      scene.add(orbitGroup);
      orbitGroup.position.set(0.0, 1.0, 0.0);

      const moonConfigs = [
        { id: 'pt1', name: 'About Me',  angle: 0,               distance: 0.80, radius: 0.08, tiltZ: 0.25,  tiltX: 0.10, color: 0xffb703 },
        { id: 'pt2', name: 'Portfolio', angle: Math.PI * 0.5,   distance: 1.40, radius: 0.12, tiltZ: -0.45, tiltX: 0.20, color: 0x8ecae6 },
        { id: 'pt3', name: 'Contact',   angle: Math.PI,         distance: 1.55, radius: 0.16, tiltZ: 0.35,  tiltX: -0.25, color: 0xcdb4db },
        { id: 'pt4', name: 'Fourth',    angle: Math.PI * 1.5,   distance: 1.35, radius: 0.13, tiltZ: -0.15, tiltX: -0.15, color: 0x90be6d }
      ];

      const moonTexture = new THREE.TextureLoader().load('moon_tex.jpg');
      const moonMeshes = [];
      const moonItems = [];

      moonConfigs.forEach(cfg => {
        // 1. Subgroup defining this moon's unique tilted orbital plane
        const subGroup = new THREE.Group();
        subGroup.rotation.order = 'ZXY';
        subGroup.rotation.z = cfg.tiltZ; // Tilt left/right
        subGroup.rotation.x = cfg.tiltX; // Tilt forward/back
        subGroup.rotation.y = cfg.angle; // Initial orbital position
        orbitGroup.add(subGroup);

        // 2. Moon Mesh placed along the subgroup's local +Z axis
        const geom = new THREE.SphereGeometry(cfg.radius, 32, 32);
        const mat = new THREE.MeshLambertMaterial({ 
          map: moonTexture,
          color: cfg.color 
          });
        const mesh = new THREE.Mesh(geom, mat);
        mesh.position.set(0, 0, cfg.distance); // +Z keeps your original focusMoon() math working!
        mesh.userData = { id: cfg.id, name: cfg.name, baseAngle: cfg.angle };

        // Red Hover Outline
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

        // Hover Callout Label
        const callout = document.createElement('div');
        callout.className = 'moon-callout';
        callout.textContent = cfg.name;
        labelsLayer.appendChild(callout);

        subGroup.add(mesh);
        moonMeshes.push(mesh);
        // Save subGroup in moonItems so animate() can spin it
        moonItems.push({ subGroup, mesh, outlineMesh, callout, id: cfg.id, baseAngle: cfg.angle });
      });
      
      // 5. Orbit Rotation State (Scroll-driven 360 deg + Smooth click-to-focus)
      let targetOrbitY = 0;
      const clock = new THREE.Clock();

      function updateScrollOrbit() {
        const maxScroll = document.documentElement.scrollHeight - window.innerHeight;
        if (maxScroll > 0) {
          const scrollFraction = Math.max(0, Math.min(1, window.scrollY / maxScroll));
          targetOrbitY = scrollFraction * Math.PI * 2; // Full 360 degrees from top to bottom
        }
      }

      window.addEventListener('scroll', updateScrollOrbit);

      // Swing the selected moon to the front (+Z)
      function focusMoon(baseAngle) {
        // Use the first subgroup's current offset as the shared scroll/focus angle
        const currentOffset = moonItems[0].subGroup.rotation.y - moonItems[0].baseAngle;
        const desiredOffset = -baseAngle;
        const diff = Math.atan2(Math.sin(desiredOffset - currentOffset), Math.cos(desiredOffset - currentOffset));
        targetOrbitY = currentOffset + diff;
      }

      // Shared selection handler for both 3D moons and left-side bookmarks
      function selectLandmark(id, shouldRotate) {
        document.querySelectorAll('.bookmark-item').forEach(el => {
          const targetChild = el.querySelector('.bookmark-content');
          if (el.dataset.id === id) {
            el.classList.add('revealed');
            if (targetChild) targetChild.classList.add('revealed');
          } else {
            el.classList.remove('revealed');
            if (targetChild) targetChild.classList.remove('revealed');
          }
        });

        if (window.Shiny) {
          Shiny.setInputValue('selected_landmark', id, { priority: 'event' });
        }

        if (shouldRotate) {
          const item = moonItems.find(m => m.id === id);
          if (item) focusMoon(item.baseAngle);
        }
      }

      // Attach click listeners to left-side bookmarks
      document.querySelectorAll('.bookmark-item').forEach(item => {
        item.querySelector('.bookmark-tab').addEventListener('click', function() {
          const isAlreadyOpen = item.classList.contains('revealed');
          const targetChild = item.querySelector('.bookmark-content');
          if (isAlreadyOpen) {
            item.classList.remove('revealed');
            if (targetChild) targetChild.classList.remove('revealed');
          } else {
            selectLandmark(item.dataset.id, true);
          }
        });
      });

      // 6. Raycaster for Hover & Click directly on 3D Moons
      const raycaster = new THREE.Raycaster();
      const mouse = new THREE.Vector2(-999, -999);
      let hoveredMoon = null;

      window.addEventListener('mousemove', function(event) {
        mouse.x = (event.clientX / window.innerWidth) * 2 - 1;
        mouse.y = -(event.clientY / window.innerHeight) * 2 + 1;
      });

      window.addEventListener('click', function(event) {
        // Ignore clicks on open bookmark UI elements
        if (event.target.closest('#bookmarks-drawer')) return;
        if (hoveredMoon) {
          selectLandmark(hoveredMoon.userData.id, true);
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

          // 1. Always get the moon's current 3D world position
          item.mesh.getWorldPosition(worldPos);

          // 2. Check if Jupiter is directly between the camera and this moon
          rayDir.subVectors(worldPos, camera.position);
          const distToMoon = rayDir.length();
          rayDir.normalize();

          occlusionRay.set(camera.position, rayDir);
          const jupHits = occlusionRay.intersectObject(jup_sphere, false);
          const isBehindJupiter = (jupHits.length > 0 && jupHits[0].distance < distToMoon);

          if (isBehindJupiter) {
            item.callout.classList.remove('is-visible', 'is-hovered');
          } else {
            // 3. Project 3D position to 2D screen coordinates every frame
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
      function animate() {
        requestAnimationFrame(animate);
        const delta = clock.getDelta();
        const elapsed = clock.getElapsedTime();

        // 0. Twinkle background stars & rotate very slowly
        for (let i = 0; i < starCount; i++) {
          const data = starData[i];
          const twinkle = 0.65 + 0.35 * Math.sin(elapsed * data.speed + data.phase);
          starGeometry.colors[i].copy(data.baseColor).multiplyScalar(twinkle);
        }
        starGeometry.colorsNeedUpdate = true;
        starField.rotation.y += 0.008 * delta; // Optional ultra-slow cosmic drift

        // 1. Jupiter rotates slowly regardless of scroll
        jup_sphere.rotation.y += 0.12 * delta;

        // 2. Smoothly interpolate each subgroup along its own tilted track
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
      
      // React to vertical scroll of the website, tracking the proportion
      // of the website already scrolled and sending that as an input
      // to R Shiny server.
      let scrollTimeout;
        
        $(window).on('scroll', function() {
          // Throttle updates to every 100ms for better performance
          clearTimeout(scrollTimeout);
          scrollTimeout = setTimeout(function() {
            
            let scrollTop = $(window).scrollTop();
            let docHeight = $(document).height();
            let winHeight = $(window).height();
            let scrollableHeight = docHeight - winHeight;
            
            // Avoid division by zero if page doesn't scroll
            let scrollPercent = scrollableHeight > 0 
              ? Math.round((scrollTop / scrollableHeight) * 100) 
              : 0;
            
            // Clamp between 0 and 100 (handles iOS/Mac bounce scrolling)
            scrollPercent = Math.min(100, Math.max(0, scrollPercent));
            
            // Send to Shiny as input$scroll_pct
            Shiny.setInputValue('scroll_pct', scrollPercent);
            
          }, 50); 
        });