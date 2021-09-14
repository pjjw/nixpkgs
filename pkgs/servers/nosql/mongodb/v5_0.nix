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
  version = "5.0.2";
  sha256 = "sha256-iHdCTnVowgliXqfti8OHEIh6sBMxUNH6cThZ2wBk4xU=";
  patches =
    [ ./forget-build-dependencies-4-2.patch ]
      ++ lib.optionals stdenv.isDarwin [ ./asio-no-experimental-string-view-4-2.patch ]
    ;
}
