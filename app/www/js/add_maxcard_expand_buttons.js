document.addEventListener("DOMContentLoaded", function () {
  // 1. Create a single reusable backdrop overlay attached directly to <body>
  const overlay = document.createElement("div");
  overlay.id = "custom-card-fullscreen-overlay";
  document.body.appendChild(overlay);

  let activeCard = null;
  let placeholder = null;
  let activeBtn = null;

  // Helper to force Shiny outputs, HTMLWidgets, and Three.js to recalculate dimensions
  function triggerResize() {
    window.dispatchEvent(new Event("resize"));
    if (window.HTMLWidgets) {
      window.HTMLWidgets.staticRender();
    }
  }

  function exitFullscreen() {
    if (!activeCard) return;

    // Restore card back to its exact original position in the DOM
    activeCard.classList.remove("is-custom-fullscreen");
    if (placeholder && placeholder.parentNode) {
      placeholder.parentNode.insertBefore(activeCard, placeholder);
      placeholder.remove();
    }

    if (activeBtn) {
      activeBtn.innerHTML = getExpandIcon() + "<span>Expand</span>";
    }

    overlay.classList.remove("active");
    document.body.style.overflow = "";

    activeCard = null;
    placeholder = null;
    activeBtn = null;

    setTimeout(triggerResize, 50);
  }

  function enterFullscreen(card, btn) {
    if (activeCard) exitFullscreen();

    activeCard = card;
    activeBtn = btn;

    // Leave a marker where the card used to live
    placeholder = document.createElement("div");
    placeholder.style.display = "none";
    card.parentNode.insertBefore(placeholder, card);

    // Move the live card into the <body> overlay
    card.classList.add("is-custom-fullscreen");
    overlay.appendChild(card);
    card.classList.add("active");
    overlay.classList.add("active");
    document.body.style.overflow = "hidden";

    btn.innerHTML = getCloseIcon() + "<span>Close</span>";

    setTimeout(triggerResize, 50);
  }

  function getExpandIcon() {
    return `<svg xmlns="http://w3.org" width="14" height="14" fill="currentColor" viewBox="0 0 16 16"><path fill-rule="evenodd" d="M5.828 10.172a.5.5 0 0 0-.707 0l-4.096 4.096V11.5a.5.5 0 0 0-1 0v3.975a.5.5 0 0 0 .5.5H4.5a.5.5 0 0 0 0-1H1.732l4.096-4.096a.5.5 0 0 0 0-.707m4.344-4.344a.5.5 0 0 0 .707 0l4.096-4.096V4.5a.5.5 0 1 0 1 0V.525a.5.5 0 0 0-.5-.5H11.5a.5.5 0 0 0 0 1h2.768l-4.096 4.096a.5.5 0 0 0 0 .707"/></svg>`;
  }

  function getCloseIcon() {
    return `<svg xmlns="http://w3.org" width="14" height="14" fill="currentColor" viewBox="0 0 16 16"><path d="M2.146 2.854a.5.5 0 1 1 .708-.708L8 7.293l5.146-5.147a.5.5 0 0 1 .708.708L8.707 8l5.147 5.146a.5.5 0 0 1-.708.708L8 8.707l-5.146 5.147a.5.5 0 0 1-.708-.708L7.293 8z"/></svg>`;
  }

  // 2. Inject the custom Expand button onto every .maxcard (handles dynamic Shiny UI too)
  function attachButtons(root = document) {
    root.querySelectorAll(".maxcard").forEach((card) => {
      if (card.dataset.hasCustomExpand) return;
      card.dataset.hasCustomExpand = "true";

      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "custom-card-expand-btn";
      btn.innerHTML = getExpandIcon() + "<span>Expand</span>";

      btn.addEventListener("click", function (e) {
        e.stopPropagation();
        if (activeCard === card) {
          card.classList.remove("active");
          exitFullscreen();
        } else {
          enterFullscreen(card, btn);
        }
      });

      card.appendChild(btn);
    });
  }

  // Initial scan + observer for cards rendered dynamically via renderUI()
  attachButtons();
  const observer = new MutationObserver((mutations) => {
    mutations.forEach((m) => {
      m.addedNodes.forEach((node) => {
        if (node.nodeType === 1) attachButtons(node);
      });
    });
  });
  observer.observe(document.body, { childList: true, subtree: true });

  // Allow closing with the Escape key or clicking the dark backdrop
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && activeCard) exitFullscreen();
  });

  overlay.addEventListener("click", (e) => {
    if (e.target === overlay) exitFullscreen();
  });
});
