{
  flake.meta = rec {
    name = "Anish Pallati";
    email = "i@anish.land";
    signingKey = "B1CA832135A8C503";
    sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDwjDM2gTgro+aN81I65BFexfLXq1u/8AJ3PmCTX5X/a i@anish.land";
    mldsaSshKeyFile = ./user-keys/anish.mldsa44-ed25519.pub;
    did = "did:plc:nvbsuawu5z3ezo6ozbii73jn";

    domain = "anish.land";
    tailnetDomain = "ts.${domain}";
    idpDomain = "idp.${domain}";
    idpUrl = "https://${idpDomain}";
  };
}
