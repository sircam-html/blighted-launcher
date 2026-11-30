{
  description = "BlightedLauncher 0.1.0 AppImage on NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        pname = "blighted-launcher";
        version = "0.1.0";

        src = pkgs.fetchurl {
          url = "https://github.com/BlightedEmu/blighted-emu/releases/download/launcher-v0.1.0/BlightedLauncher_0.1.0_amd64.AppImage";
          hash = "sha256-kWQtRMMNbKEnktX+2e77eI0k/RgmhZ/dcECA34Z6LgE=";
        };

        appimageContents = pkgs.appimageTools.extract {
          inherit pname version src;
        };

        unwrapped = pkgs.appimageTools.wrapType2 {
          inherit pname version src;

          # The AppImage carries its own WebKitGTK/GTK libs. We only add the
          # small host tools the launcher and its AppRun hook call by name.
          extraPkgs = pkgs: with pkgs; [
            bash
            coreutils
            bubblewrap
            dbus
            glib
            gsettings-desktop-schemas
            hicolor-icon-theme
            shared-mime-info
            xdg-utils
          ];

          extraInstallCommands = ''
            install -m 444 -D ${appimageContents}/BlightedLauncher.desktop \
              $out/share/applications/${pname}.desktop
            substituteInPlace $out/share/applications/${pname}.desktop \
              --replace-quiet 'Exec=BlightedLauncher' 'Exec=${pname}'

            for size in 32x32 128x128 256x256 512x512; do
              icon="${appimageContents}/usr/share/icons/hicolor/$size/apps/BlightedLauncher.png"
              if [ -f "$icon" ]; then
                install -m 444 -D "$icon" \
                  "$out/share/icons/hicolor/$size/apps/BlightedLauncher.png"
              fi
            done
          '';

          meta = with pkgs.lib; {
            description = "Blighted New World emulator launcher";
            homepage = "https://github.com/BlightedEmu/blighted-emu";
            license = licenses.gpl3Only;
            platforms = [ "x86_64-linux" ];
          };
        };

        launcher = pkgs.symlinkJoin {
          name = "${pname}-${version}";
          paths = [ unwrapped ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            # Upstream notes the AppImage can crash on Wayland; X11 is the safe
            # default. Override with GDK_BACKEND=wayland if it works for you.
            wrapProgram $out/bin/${pname} \
              --set GDK_BACKEND "''${GDK_BACKEND:-x11}"
          '';
        };
      in
      {
        packages.default = launcher;

        apps.default = {
          type = "app";
          program = "${launcher}/bin/${pname}";
        };
      });
}
