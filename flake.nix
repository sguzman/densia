{
  description = "Densia comparative language lab";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/64ac961a07ffd23b52f06ae9f6e6fc84dad7906e";
  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
      bloodFor = pkgs: pkgs.callPackage ./nix/blood.nix { };
    in {
      packages = eachSystem (system:
        let pkgs = import nixpkgs { inherit system; }; in {
          blood = bloodFor pkgs;
        });
      devShells = eachSystem (system:
        let pkgs = import nixpkgs { inherit system; }; in {
          default = pkgs.mkShell {
            packages = with pkgs; [ uiua gcc rustc cargo python3 ruby sbcl vlang time git clang lld (bloodFor pkgs) ]
              ++ pkgs.lib.optionals (system == "x86_64-linux") [ pkgs.nasm ];
          };
        });
    };
}
