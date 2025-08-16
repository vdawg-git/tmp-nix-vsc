{ pkgs, lib, ... }:

let
  filesToApply = [
    ./vscode.css # Nice rounding
    ./gruvbox.css # Changes some colors (icons get a sepia filter)
  ];

  vscode = pkgs.vscode;

  workbenchPath = "lib/vscode/resources/app/out/vs/code/electron-sandbox/workbench/workbench.html";

  cssFile = pkgs.writeText "custom-vscode.css" (
    lib.pipe filesToApply [
      (map (filePath: builtins.readFile filePath))
      (builtins.concatStringsSep "\n")
    ]
  );

  postBuild = ''
    set -euo pipefail

    workbenchPath=${workbenchPath}
    workbenchIn="${vscode}"/"$workbenchPath"
    workbenchOut="$out"/"$workbenchPath"

    if [ -z "$workbenchIn" ]; then
      echo "No workspace.html found. Cannot modify CSS. Aborting.."
      exit 1
    fi

    install -v "$workbenchIn" "$workbenchOut"

    # Just to test we clear the file. Everything still works, whut
    sed --in-place 's/.*//' $workbenchOut

    # sed --in-place 's/<meta\s+http-equiv="Content-Security-Policy"[\s\S]*?\/>//' $workbenchOut

    # substituteInPlace $workbenchOut \
    # --replace-fail '</html>' "<style>$(cat ${cssFile})</style></html>"
  '';

in
pkgs.symlinkJoin {
  inherit (vscode)
    name
    pname
    version
    meta
    ;

  paths = [ vscode ];

  inherit postBuild;
}
