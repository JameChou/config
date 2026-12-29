// Counteract only the tab zoom. Firefox still applies the monitor's scale.
(async () => {
  let zoom = 1;
  try {
    zoom = await browserBg.tabs.getZoom(await ownTabId());
  } catch {
    // The command line should still open on pages without zoom support.
  }
  document.documentElement.style.setProperty("--tridactyl-page-zoom", zoom);
  await tri.excmds.fillcmdline_notrail();
})();
