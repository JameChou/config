// Tridactyl adds its iframe lazily. Keep the same scale for every command.
(() => {
  if (window !== window.top) return;

  const root = document.documentElement;
  const selector = 'iframe#cmdline_iframe[src^="moz-extension://"][src$="/static/commandline.html"]';
  let frame;
  let zoom = 1;

  function resize() {
    const body = frame?.contentDocument?.body;
    if (!body) return;
    // Firefox rounds the two device pixel ratios independently.
    const scale = frame.contentWindow.devicePixelRatio / window.devicePixelRatio * zoom;
    root.style.setProperty("--tridactyl-frame-height", body.offsetHeight * scale + "px");
  }

  async function syncZoom() {
    if (!frame || frame.classList.contains("hidden")) return;
    try {
      zoom = await browserBg.tabs.getZoom(await ownTabId());
    } catch {
      zoom = 1;
    }
    root.style.setProperty("--tridactyl-page-zoom", zoom);
    resize();
  }

  const sizeObserver = new ResizeObserver(resize);
  const visibilityObserver = new MutationObserver(syncZoom);
  function attach() {
    const next = document.querySelector(selector);
    if (!next || frame === next) return;
    frame = next;
    visibilityObserver.disconnect();
    visibilityObserver.observe(frame, { attributes: true, attributeFilter: ["class"] });
    frame.addEventListener("load", () => {
      const body = frame.contentDocument?.body;
      if (!body) return;
      sizeObserver.disconnect();
      sizeObserver.observe(body);
      frame.setAttribute("data-tridactyl-fixed", "");
      syncZoom();
    });
  }

  new MutationObserver(attach).observe(root, { childList: true });
  window.addEventListener("resize", syncZoom);
  attach();
})();
