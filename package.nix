{
  lib,
  stdenv,
  fetchurl,
  zstd,
  autoPatchelfHook,
  makeWrapper,
  libseccomp,
  fontconfig,
  hyprland,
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
  wrapGAppsHook3,
  systemdMinimal,
  pipewire,
  jack2,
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
      autoPatchelfHook
      wrapGAppsHook3
      makeWrapper
    ];

    # preBuild = ''
    #   addAutoPatchelfSearchPath $out/opt/docker-desktop/
    # '';
    installPhase = ''
        mkdir -p $out/share/applications
        mkdir $out/bin
        ls -l
        cp -r usr $out/
        cp -r opt $out/
        ln -s $out/opt/docker-desktop/* $out/bin/
        ln -s $out/opt/docker-desktop/bin/* $out/bin/
      # runHook autoPatchelfHook
      patchelf --add-needed libEGL.so $out/opt/docker-desktop/Docker\ Desktop
      patchelf --add-needed libGL.so $out/opt/docker-desktop/Docker\ Desktop
      patchelf --add-needed libGLESv2.so $out/opt/docker-desktop/Docker\ Desktop
      patchelf --add-needed libvulkan.so.1 $out/opt/docker-desktop/Docker\ Desktop
      patchelf --add-needed libvk_swiftshader.so $out/opt/docker-desktop/Docker\ Desktop

        ln -s $out/opt/*
    '';
    postFixup = ''
      substituteInPlace $out/usr/share/applications/docker-desktop.desktop \
        --replace-fail '/opt/' "$out/opt/"
      substituteInPlace $out/usr/share/applications/docker-desktop-uri-handler.desktop \
        --replace-fail '/opt/' "$out/opt/"
    '';
    buildInputs = [
      libX11
      systemdMinimal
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
    targetPkgs = pkgs: [
      docker-desktop
      hyprland
      libX11
      systemdMinimal
      docker-credential-helpers
      zstd
      gcc
      libseccomp
      fontconfig
      libcap_ng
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
    multiPkgs = pkgs: [
      hyprland
      libX11
      systemdMinimal
      docker-credential-helpers
      zstd
      gcc
      libseccomp
      fontconfig
      libcap_ng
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
    extraInstallCommands = ''
      # ln -s ${docker-desktop}/opt $out/opt
      # ln -s ${docker-desktop}/usr $out/usr
      # ln -s ${docker-desktop}/share $out/share
      # ln -s ${docker-desktop}/opt/docker-desktop/Docker\ Desktop $out/docker-desktop
      # ln -s ${docker-desktop}/share/applications/docker-desktop.desktop $out/share/applications/docker-desktop.desktop
      # ln -s ${docker-desktop}/share/applications/docker-desktop-uri-handler.desktop $out/share/applications/docker-desktop-uri-handler.desktop
      ln -s ${docker-desktop}/usr/share $out
      ln -s ${docker-desktop}/opt $out
    '';
    runScript = "docker-desktop";
  }
