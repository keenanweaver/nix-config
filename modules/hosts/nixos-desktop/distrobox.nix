{
  configurations.nixos.nixos-desktop.module =
    { lib, config, ... }:
    {
      home-manager.users.${config.my.user} =
        {
          config,
          pkgs,
          ...
        }:
        {
          home.packages = with pkgs; [
            (writeShellScriptBin "bootstrap-distrobox" ''
              if [[ "$CONTAINER_ID" =~ ^exodos ]]; then
                sudo apt install -y          \
                  alsa                       \
                  ffmpeg                     \
                  kdialog                    \
                  konsole                    \
                  libnss3                    \
                  libslirp0                  \
                  lsb-release                \
                  openjdk-21-jre             \
                  pipewire                   \
                  plasma-desktop             \
                  wireplumber

                sudo ln -s ${config.xdg.dataHome}/distrobox/exodos/dosbox/dosbox /usr/bin/dosbox
                sudo ln -s ${config.xdg.dataHome}/distrobox/exodos/dbgl/dbgl /usr/bin/dbgl

                # Build obs-gamecapture
                rm -rf ${config.xdg.cacheHome}/obs-vkcapture
                sudo apt install -y          \
                  cmake                      \
                  libobs-dev                 \
                  libvulkan-dev              \
                  libgl1-mesa-dev            \
                  libegl1-mesa-dev           \
                  libx11-dev                 \
                  libxcb1-dev                \
                  libwayland-dev             \
                  wayland-protocols          \
                  pkg-config
                git clone https://github.com/nowrep/obs-vkcapture.git ${config.xdg.cacheHome}/obs-vkcapture
                pushd ${config.xdg.cacheHome}/obs-vkcapture
                mkdir build && cd build
                cmake -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release ..
                make && sudo make install
                popd
              elif [[ "$CONTAINER_ID" =~ ^cachyos ]]; then
                sudo pacman -Syu --needed --noconfirm \
                  breeze                              \
                  cachyos-gaming-meta                 \
                  kde-gtk-config                      \
                  lib32-mesa                          \
                  lib32-vulkan-radeon                 \
                  mesa                                \
                  plasma-integration                  \
                  vulkan-radeon
              fi
            '')
          ];
          programs =
            let
              exodosPath = ''
                if [ "''${CONTAINER_ID:-}" = "exodos" ]; then
                  PATH="${config.xdg.dataHome}/distrobox/exodos/dosbox:${config.xdg.dataHome}/distrobox/exodos/dbgl:$PATH"
                fi
              '';
            in
            {
              bash.initExtra = lib.mkAfter exodosPath;
              distrobox.containers = {
                cachyos.image = "docker.io/cachyos/cachyos:latest";
                exodos = {
                  image = "docker.io/library/ubuntu:24.04";
                  init = true;
                };
              };
              zsh.initContent = lib.mkAfter exodosPath;
            };
        };
    };
}
