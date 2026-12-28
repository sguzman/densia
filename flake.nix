{
  description = "Densia comparative language lab";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/64ac961a07ffd23b52f06ae9f6e6fc84dad7906e";
  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      eachSystem = nixpkgs.lib.genAttrs systems;
      bloodFor = pkgs: pkgs.callPackage ./nix/blood.nix { };
      vulkanApp = pkgs: mode:
        let
          lib = pkgs.lib;
          tools = with pkgs; [
            gcc rustc python3 ruby sbcl vlang nasm uiua (bloodFor pkgs)
            glslang spirv-tools git
          ];
        in pkgs.writeShellApplication {
          name = "densia-vulkan-${mode}";
          runtimeInputs = tools;
          text = ''
            root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
            if [[ ! -f "$root/vulkan/vkbench.c" ]]; then
              echo "Run from a Densia checkout." >&2
              exit 2
            fi
            export DENSIA_VK_INCLUDE="${pkgs.vulkan-headers}/include"
            export DENSIA_VK_LOADER="${lib.getLib pkgs.vulkan-loader}/lib"
            ${if mode == "software" then ''
              icds=("${pkgs.mesa}"/share/vulkan/icd.d/*lvp*.json)
              if [[ ! -f "''${icds[0]}" ]]; then
                echo "Mesa Lavapipe ICD missing from the pinned Nix package." >&2
                exit 2
              fi
              export VK_DRIVER_FILES="''${icds[0]}"
              unset VK_ICD_FILENAMES VK_ADD_DRIVER_FILES
            '' else ''
              # Prefer the host's installed graphics driver manifests on NixOS
              # and other Linux distributions. Explicit user selection takes priority.
              if [[ -z "''${VK_DRIVER_FILES:-}" && -z "''${VK_ICD_FILENAMES:-}" ]]; then
                for dir in /run/opengl-driver/share/vulkan/icd.d /usr/share/vulkan/icd.d; do
                  icds=("$dir"/*.json)
                  if [[ -f "''${icds[0]}" ]]; then
                    VK_DRIVER_FILES="$(IFS=:; echo "''${icds[*]}")"
                    export VK_DRIVER_FILES
                    break
                  fi
                done
              fi
            ''}
            exec python3 "$root/tools/vulkan_lab.py" "$@" --root "$root" --mode ${mode}
          '';
        };
    in {
      packages = eachSystem (system:
        let pkgs = import nixpkgs { inherit system; }; in {
          blood = bloodFor pkgs;
        } // pkgs.lib.optionalAttrs (system == "x86_64-linux") {
          vulkan-cpu = vulkanApp pkgs "software";
          vulkan-gpu = vulkanApp pkgs "hardware";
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
