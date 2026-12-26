{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage rec {
  pname = "direnv-instant";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = "Mic92";
    repo = "direnv-instant";
    rev = "059b13d114700b01d4eb9b8e200a783688000cd3";
    hash = "sha256-A1wGpVFtVI1kt1WAwqqHqz2XnzNxOH4c1BJuvj79vKY=";
  };

  cargoHash = "sha256-QxNwAXVrHzfprGKsTdDAsSvcqJBSWgOO/21wnHbYj+Y=";

  doCheck = false;

  postPatch = ''
    substituteInPlace src/mux.rs \
      --replace '            .spawn()
            .map(|_| ())' \
      '            .spawn()
            .map(|_| ());

        if *self == Multiplexer::Zellij {
            let _ = Command::new("sh").args(["-c", "sleep 0.2; zellij action focus-previous-pane"]).spawn();
        }'
  '';

  meta = with lib; {
    description = "Non-blocking direnv integration";
    homepage = "https://github.com/Mic92/direnv-instant";
    license = licenses.mit;
    mainProgram = "direnv-instant";
  };
}
