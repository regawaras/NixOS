# /etc/nixos/configuration.nix

{ config, pkgs, ... }:

{
  imports =
    [ # Sertakan hasil pemindaian perangkat keras Anda.
      ./hardware-configuration.nix
    ];

  #==============================================================
  # Bootloader (GRUB) - BAGIAN YANG DIPERBARUI
  #==============================================================
  boot.loader.grub.enable = true;
  boot.loader.grub.efiSupport = true;
  boot.loader.grub.useOSProber = true;
  # 'nodev' akan membuat NixOS otomatis mendeteksi drive EFI.
  # Jika gagal, ganti dengan path device Anda, misal: "/dev/sda".
  boot.loader.grub.devices = [ "nodev" ];

  # --- Konfigurasi systemd-boot yang lama dinonaktifkan ---
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;

  # Atur zona waktu Anda.
  time.timeZone = "Asia/Jakarta";

  # Pilih lokal sistem Anda.
  i18n.defaultLocale = "en_US.UTF-8";

  #==============================================================
  # Konfigurasi Inti untuk Aplikasi AI dan Flakes
  #==============================================================

  # 1. Izinkan instalasi paket non-free (wajib untuk driver NVIDIA).
  nixpkgs.config.allowUnfree = true;

  # 2. Aktifkan fitur eksperimental untuk Nix Flakes.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  #==============================================================
  # Konfigurasi Driver Grafis dan CUDA (untuk GPU NVIDIA)
  #==============================================================

  # 3. Konfigurasi X Server dan OpenGL untuk menggunakan driver NVIDIA.
  services.xserver.enable = true;
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.opengl = {
    enable = true;
    driSupport = true;
    driSupport32Bit = true;
  };

  # 4. Konfigurasi detail driver NVIDIA dan CUDA Toolkit.
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    open = false; # Gunakan driver proprietary, bukan open-source.
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  #==============================================================
  # Konfigurasi Window Manager (Hyprland) - BAGIAN BARU
  #==============================================================
  
  # 5. Aktifkan Hyprland.
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    # Jika menggunakan NVIDIA, baris berikut mungkin diperlukan.
    # Hapus komentar jika Anda mengalami masalah layar hitam.
    # package = pkgs.hyprland.override { withNvidia = true; };
  };

  # 6. Atur beberapa variabel lingkungan yang penting untuk Wayland.
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1"; # Untuk aplikasi berbasis Electron/Chromium
  };

  #==============================================================
  # Daftar Paket Aplikasi (Gabungan + Tambahan untuk Hyprland)
  #==============================================================

  # 7. Definisikan paket-paket yang ingin Anda instal di seluruh sistem.
  environment.systemPackages = with pkgs; [
    # Utilitas dasar
    vim
    wget
    git
    
    # Aplikasi produktivitas dan kreatif
    obsidian
    blender
    krita
    dolphin
    firefox
    brave
    neofetch
    vlc

    # --- Kebutuhan Ekosistem Hyprland ---
    kitty          # Terminal Emulator
    waybar         # Status Bar
    wofi           # Application Launcher
    mako           # Notification Daemon
    swaybg         # Wallpaper Utility
    swaylock       # Screen Locker
    wl-clipboard   # Clipboard tool untuk Wayland
    grim           # Screenshot tool
    slurp          # Pemilih area layar untuk grim
    
    # Portal agar screen sharing, dll. berfungsi
    xdg-desktop-portal-hyprland
    # --- Aplikasi Bawaan KDE (Versi Mandiri) ---
    kdeconnect-kde # <-- KDE CONNECT DITAMBAHKAN DI SINI
  ];

  #==============================================================
  # Konfigurasi Pengguna
  #==============================================================

# 8. Tambahkan pengguna Anda ke grup 'video' agar bisa mengakses GPU.
  users.users.regawaras = {
    isNormalUser = true;
    description = "regawaras";
    extraGroups = [ "networkmanager" "wheel" "video" ];
  };

  #==============================================================
  # Konfigurasi Jaringan & Layanan Lain
  #==============================================================
  
  # Aktifkan networking.
  networking.hostName = "nixos"; # Ganti sesuai keinginan
  networking.networkmanager.enable = true;

  # 9. Gunakan SDDM sebagai Display Manager untuk login.
  #    Anda bisa memilih sesi "Hyprland" saat login.
  #    KDE Plasma dinonaktifkan.
  services.xserver.displayManager.sddm.enable = true;
  # services.xserver.desktopManager.plasma5.enable = true; # Dinonaktifkan

  # Ini penting untuk memastikan NixOS bisa mengelola dirinya sendiri.
  system.stateVersion = "23.11"; # Ganti dengan versi NixOS Anda.

}
