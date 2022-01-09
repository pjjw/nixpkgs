{ lib, stdenv, fetchurl, libmediainfo, sqlite, curl, dotnetCorePackages, openssl, icu, chromaprint, makeWrapper, nixosTests }:
let
  os = if stdenv.isDarwin then "osx" else "linux";
  arch = {
    x86_64-linux = "x64";
    aarch64-linux = "arm64";
    x86_64-darwin = "x64";
  }."${stdenv.hostPlatform.system}" or (throw "Unsupported system: ${stdenv.hostPlatform.system}");

  hash = {
    x64-linux_hash = "11v7rp95vh9ixbnmda5ldfvi35f3z8gpjpl00gwi0lhikq8406s7";
    arm64-linux_hash = "055nlzqflb7w4yvkbgbf2jfwymwj4iaa00i6kbm18f1gyhkh2518";
    x64-osx_hash = "0ajz70p8ddh0ibm1x1ymzs9zyqxdz7wqkpjps6g87nwssnfg9z6f";
  }."${arch}-${os}_hash";

in stdenv.mkDerivation rec {
  pname = "lidarr";
  version = "0.8.1.2135";

  src = fetchurl {
    url = "https://github.com/lidarr/Lidarr/releases/download/v${version}/Lidarr.master.${version}.linux-core-${arch}.tar.gz";
    sha256 = hash;
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/{bin,share/${pname}-${version}}
    cp -r * $out/share/${pname}-${version}/.

    makeWrapper "${dotnetCorePackages.runtime_3_1}/bin/dotnet" $out/bin/Lidarr \
      --add-flags "$out/share/${pname}-${version}/Lidarr.dll" \
      --prefix PATH : ${lib.makeBinPath [ chromaprint ]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [
          curl sqlite openssl mono icu libmediainfo ]}

    runHook postInstall
  '';

  passthru = {
    updateScript = ./update.sh;
    tests.smoke-test = nixosTests.lidarr;
  };

  meta = with lib; {
    description = "A Usenet/BitTorrent music downloader";
    homepage = "https://lidarr.audio/";
    license = licenses.gpl3;
    maintainers = [ maintainers.etu ];
    platforms = platforms.all;
  };
}
