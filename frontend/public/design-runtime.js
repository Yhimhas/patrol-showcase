/* Load the copied design modules natively, outside Vite's source-module pipeline. */
(() => {
  const assetsRoot = new URL("./assets/", document.currentScript.src);
  let initialized = false;

  window.patrolShowcaseDesign = {
    async mount() {
      const designSystem = await import(new URL("system.js", assetsRoot).href);
      if (initialized) designSystem.default.init();
      await import(new URL("motion/motion.js", assetsRoot).href);
      await import(new URL("layout/layout.js", assetsRoot).href);
      const moments = await import(new URL("moments/moments.js", assetsRoot).href);
      await moments.mountAll();
      initialized = true;
      return () => moments.unmountAll();
    },
  };
})();
