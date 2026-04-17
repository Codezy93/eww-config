#!bin/bash/

pacman -S --needed base-devel git hyprland curl gtk3 gtk-layer-shell pango gdk-pixbuf2 libdbusmenu-gtk3 cairo glib2 gcc-libs glibc ninja meson libmpv hyprland

curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
curl -fsSL https://openclaw.ai/install.sh | bash

curl -o https://discord.com/api/download?platform=linux&format=tar.gz discord.tar.gz
tar -xf discord.tar.gz discord
cp -r $HOME/discord /opt/bin/discord

git clone https://aur.archlinux.org/yay.git
(
    cd yay
    makepkg -si
)

git clone https://github.com/elkowar/eww
(
    cd eww
    cargo build --release --no-default-features --features=wayland
    cd target/release
    chmod +x ./eww
    ./eww daemon
    ./eww open
)

git clone --single-branch https://github.com/GhostNaN/mpvpaper
(
    cd mpvpaper
    meson setup build --prefix=/usr/local
    ninja -C build
    ninja -C build install
)