{
  flake.modules.homeManager.embedded = {
    programs.vscode-universal.profiles.default = {
      extensions = [
        "probe-rs.probe-rs-debugger"
        "marus25.cortex-debug"
        "mcu-debug.debug-tracker-vscode"
        "mcu-debug.memory-view"
        "mcu-debug.rtos-views"
        "mcu-debug.peripheral-viewer"
      ];
    };
  };
}
