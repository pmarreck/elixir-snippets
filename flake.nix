{
  description = "Checks for the standalone Elixir examples";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }: {
    checks = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (system:
      let
        pkgs = import nixpkgs { inherit system; };
        elixir = pkgs.fetchurl {
          url = "https://github.com/elixir-lang/elixir/releases/download/v1.20.5/elixir-otp-28.zip";
          hash = "sha256-R3IPOxGma76+6rtK8EXDUISz+VRLuC2eZ9eNP3fkXAk=";
        };
      in {
        test = pkgs.runCommand "elixir-snippets-tests" {
          nativeBuildInputs = [ pkgs.beam.interpreters.erlang_28 pkgs.unzip ];
          src = ./.;
        } ''
          unzip -q ${elixir} -d "$TMPDIR/elixir"
          patchShebangs "$TMPDIR/elixir/bin"
          export PATH="$TMPDIR/elixir/bin:$PATH"
          export ELIXIR_ERL_OPTIONS="+S 2:2 +SDcpu 1 +SDio 1"
          cd "$src"

          elixir -e '
            files = Path.wildcard("*.exs")
            if files == [], do: raise("No Elixir examples to check")

            for file <- files do
              Code.string_to_quoted!(File.read!(file), file: file)
            end

            IO.puts("Parsed #{length(files)} Elixir examples")
          '

          elixir rle.exs
          for example in functional_fizzbuzz_without_conditionals maze_generator regexex; do
            elixir "$example.exs" test
          done

          touch "$out"
        '';
      });
  };
}
