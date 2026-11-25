{
  lib,
  pkgs,
  ...
}: let
  wifiInterface = "wifi-ext";
  supplicant = "wpa_supplicant-${wifiInterface}.service";
  checkEvery = 30;
  restartAfter = 300;

  watchdog = pkgs.writeShellApplication {
    name = "wifi-watchdog";
    runtimeInputs = [pkgs.wpa_supplicant pkgs.systemd pkgs.gnugrep];
    text = ''
      down=0
      while sleep ${toString checkEvery}; do
        status=$(wpa_cli -i ${wifiInterface} status 2>/dev/null || true)
        if grep -qx 'wpa_state=COMPLETED' <<<"$status"; then
          down=0
          continue
        fi
        down=$((down + ${toString checkEvery}))
        if [ "$down" -ge ${toString restartAfter} ]; then
          echo "${wifiInterface} not associated for ''${down}s, restarting ${supplicant}"
          systemctl restart ${supplicant}
          down=0
        fi
      done
    '';
  };
in {
  systemd.services.wifi-watchdog = {
    description = "Restart wpa_supplicant when ${wifiInterface} stays disconnected";
    wantedBy = ["multi-user.target"];
    after = [supplicant];
    serviceConfig = {
      ExecStart = lib.getExe watchdog;
      Restart = "always";
      RestartSec = 10;
    };
  };
}
