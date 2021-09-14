{ stdenv, callPackage, lib, sasl, boost, Security, CoreFoundation, cctools }:

let
  buildMongoDB = callPackage ./mongodb.nix {
    inherit sasl;
    inherit boost;
    inherit Security;
    inherit CoreFoundation;
    inherit cctools;
  };
in buildMongoDB {
  version = "4.0.26";
  sha256 = "sha256-nBzdHfDUUzRJVpGtD7+hVIuz5hY5TpQb0wPXZozRcIg=";
  excludePlatforms = [ "aarch64-darwin" ];
  patches =
    [ ./forget-build-dependencies.patch ./mozjs-45_fix-3-byte-opcode.patch ];
    # ++ lib.optionals stdenv.isDarwin [ ./asio-no-experimental-string-view.patch ];
}
