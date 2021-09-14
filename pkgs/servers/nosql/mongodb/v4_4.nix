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
  version = "4.4.8";
  sha256 = "sha256-b5vWYm72HsPNkFH/hXa/SZk23pnE/DVR+L3k6bpQSpc=";
  patches =
    [ ./forget-build-dependencies-4-2.patch ]
      ++ lib.optionals stdenv.isDarwin [ ./asio-no-experimental-string-view-4-2.patch ]
    ;
}
