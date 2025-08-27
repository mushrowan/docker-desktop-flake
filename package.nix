{
  lib,
  stdenv,
  fetchurl,
  zstd,
  autoPatchelfHook,
  makeWrapper,
  libseccomp,
  glibc,
  libcap_ng,
  alsa-lib,
  nss,
  gtk3,
  mesa,
  gcc,
  patchelf,
  docker,
  qemu,
  libX11,
  docker-credential-helpers,
  wrapGAppsHook3,
  systemdMinimal,
  pipewire,
  jack2,
}:
stdenv.mkDerivation rec {
  pname = "docker-desktop";
  version = "1.0";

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
    patchelf
  ];
  buildInputs = [
    libX11
    systemdMinimal
    docker-credential-helpers
    zstd
    gcc
    libseccomp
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
  propagatedBuildInputs = buildInputs;
  installPhase = ''
    runHook preInstall

    mkdir $out

    mv * $out/

    mkdir $out/bin
    mkdir -p $out/share/applications
    mkdir -p $out/lib/systemd/user


    substitute $out/usr/share/applications/docker-desktop.desktop \
      $out/share/applications/docker-desktop.desktop \
      --replace-fail '/opt/' "$out/opt/"
    substitute $out/usr/share/applications/docker-desktop-uri-handler.desktop \
      $out/share/applications/docker-desktop-uri-handler.desktop \
      --replace-fail '/opt/' "$out/opt/"
    substituteInPlace $out/opt/docker-desktop/linuxkit/boot.img "/opt/" "$out/opt"

    # chmod 0644 $out/lib/systemd/user/docker-desktop.service
    # chmod 0644 $out/lib/systemd/system/docker-desktop.service

    cp "$out/opt/docker-desktop/Docker Desktop" $out/bin/docker-desktop
    cp $out/opt/docker-desktop/icudtl.dat $out/opt/docker-desktop/bin/
    cp $out/opt/docker-desktop/icudtl.dat $out/bin/
    wrapProgram "$out/opt/docker-desktop/bin/com.docker.backend" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/com.docker.build" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/com.docker.diagnose" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/com.docker.url-handler" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/com.docker.webgpu-runtime" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/docker-credential-pass" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/docker-desktop" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/extension-admin" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/virtiofsd" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/Docker Desktop" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/chrome-sandbox" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/chrome_crashpad_handler" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/bin/com.docker.backend" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/resources/app.asar.unpacked/build/Release/obj.target/pty.node" --run "cd $out/opt/docker-desktop"
    wrapProgram "$out/opt/docker-desktop/resources/app.asar.unpacked/build/Release/pty.node" --run "cd $out/opt/docker-desktop"

    runHook postInstall
  '';

  fixupPhase = ''
    runHook preFixup

    # runHook autoPatchelfHook
    patchelf --add-needed libEGL.so $out/opt/docker-desktop/.Docker\ Desktop-wrapped
    patchelf --add-needed libGL.so $out/opt/docker-desktop/.Docker\ Desktop-wrapped
    patchelf --add-needed libGLESv2.so $out/opt/docker-desktop/.Docker\ Desktop-wrapped
    patchelf --add-needed libvulkan.so.1 $out/opt/docker-desktop/.Docker\ Desktop-wrapped
    patchelf --add-needed libvk_swiftshader.so $out/opt/docker-desktop/.Docker\ Desktop-wrapped

    # for lib.getExe
    makeWrapper "$out/opt/docker-desktop/Docker Desktop" "$out/bin/docker-desktop" --run "cd $out/opt/docker-desktop"

    runHook postFixup
  '';

  meta = {
    description = "Docker Desktop client";
    homepage = "https://www.docker.com/products/docker-desktop";
    license = lib.licenses.unfree;
    maintainers = [];
    platforms = ["x86_64-linux"];
    mainProgram = "docker-desktop";
  };
}
