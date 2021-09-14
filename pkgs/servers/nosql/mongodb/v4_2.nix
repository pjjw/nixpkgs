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
  version = "4.2.16";
  sha256 = "sha256-11Ca6jGz3yyeHDqksK1Kp1L2vat/1O+t1NApE3eXe8o=";
  patches =
    [ ./forget-build-dependencies-4-2.patch ]
    ++ lib.optionals stdenv.isDarwin [ ./asio-no-experimental-string-view-4-2.patch ];
}
