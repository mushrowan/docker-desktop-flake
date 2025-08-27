{
  lib,
  libGL,
  libxcb,
  xcb-proto,
  xcbutil,
  cups,
  expat,
  pango,
  cairo,
  libxkbcommon,
  libXcomposite,
  libXdamage,
  libXfixes,
  dbus,
  stdenv,
  libxext,
  libXrandr,
  libgbm,
  fetchurl,
  zstd,
  nspr,
  makeWrapper,
  wayland,
  libseccomp,
  at-spi2-atk,
  fontconfig,
  hyprland,
  glib,
  wireplumber,
  glibc,
  libcap_ng,
  buildFHSEnv,
  alsa-lib,
  nss,
  gtk3,
  mesa,
  gcc,
  docker,
  qemu,
  libX11,
  docker-credential-helpers,
  systemdMinimal,
  pipewire,
  jack2,
  gnome-keyring,
  polkit,
  polkit_gnome,
}: let
  pname = "docker-desktop";
  version = "1.0";

  meta = {
    description = "Docker Desktop client";
    homepage = "https://www.docker.com/products/docker-desktop";
    license = lib.licenses.unfree;
    maintainers = [];
    platforms = ["x86_64-linux"];
    mainProgram = pname;
  };
  docker-desktop = stdenv.mkDerivation {
    inherit pname version meta;

    src = fetchurl {
      url = "https://desktop.docker.com/linux/main/amd64/202357/docker-desktop-x86_64.pkg.tar.zst";
      hash = "sha256-lI+x0m++cxZ/6NuTL1Nemkx4cnB9KAiI9gv3o7pd4Vw=";
    };
    sourceRoot = ".";

    # dontAutoPatchelf = true;
    nativeBuildInputs = [
      # wrapGAppsHook3
      makeWrapper
    ];

    installPhase = ''
       mkdir -p $out/share/applications
       mkdir $out/bin
       ls -l
       cp -r usr $out/
       cp -r opt $out/
       ln -s $out/opt/docker-desktop/* $out/bin/
       ln -s $out/opt/docker-desktop/bin/* $out/bin/
      patchelf \
       --add-needed libEGL.so $out/opt/docker-desktop/libEGL.so --add-needed libGLESv2.so $out/opt/docker-desktop/libGLESv2.so --add-needed libvulkan.so.1 $out/opt/docker-desktop/libvulkan.so.1 --add-needed libvk_swiftshader.so $out/opt/docker-desktop/libvk_swiftshader.so \
       --add-rpath $out/opt/docker-desktop/ --force-rpath $out/opt/docker-desktop/Docker\ Desktop
    '';
    postFixup = ''
      substituteInPlace $out/usr/lib/systemd/user/docker-desktop.service \
        --replace-fail '/opt/' "$out/opt/"
      substituteInPlace $out/usr/share/applications/docker-desktop.desktop \
        --replace-fail '/opt/' "$out/opt/"
      substituteInPlace $out/usr/share/applications/docker-desktop-uri-handler.desktop \
        --replace-fail '/opt/' "$out/opt/"
    '';
    buildInputs = [
      libX11
      systemdMinimal
      libGL
      docker-credential-helpers
      zstd
      gcc
      libseccomp
      libcap_ng
      fontconfig
      glibc
      alsa-lib
      nss
      gtk3
      mesa
      docker
      qemu
      pipewire
      jack2
    ];
  };
in
  buildFHSEnv {
    inherit pname version meta;
    profile = ''
      export SYSTEMD_UNIT_PATH=${docker-desktop}/usr/lib/systemd/user/
      systemctl --user link ${docker-desktop}/usr/lib/systemd/user/docker-desktop.service
      # systemctl link ${docker-desktop}/usr/lib/systemd/user/docker-desktop.service
    '';
    targetPkgs = pkgs: [
      docker-desktop
      alsa-lib
      at-spi2-atk
      libGL
      cairo
      cups
      dbus
      docker
      docker-credential-helpers
      expat
      fontconfig
      gcc
      glib
      glibc
      gnome-keyring
      gtk3
      hyprland
      jack2
      libX11
      libXrandr
      libcap_ng
      libgbm
      libseccomp
      libxcb
      libxext
      mesa
      nspr
      nss
      pango
      pipewire
      polkit
      polkit_gnome
      qemu
      systemdMinimal
      wayland
      wireplumber
      xcb-proto
      xcbutil
      libxkbcommon
      libXcomposite

      libXdamage
      libXfixes
      zstd
    ];
    extraInstallCommands = ''
      mkdir -p $out/share/applications
      mkdir -p $out/lib/systemd/user
      ln -s ${docker-desktop}/usr/lib/systemd/user/docker-desktop $out/lib/systemd/user/
      ln -s ${docker-desktop}/usr/share/applications/docker-desktop.desktop $out/share/applications/docker-desktop.desktop
      ln -s ${docker-desktop}/usr/share/applications/docker-desktop-uri-handler.desktop $out/share/applications/docker-desktop-uri-handler.desktop
      # ln -s ${docker-desktop}/usr/share $out
      # ln -s ${docker-desktop}/opt $out
      mkdir $out/source
      cp -r ${docker-desktop} $out/source/
    '';
    runScript = "'Docker Desktop'";
    # runScript = "docker-desktop";
  }
