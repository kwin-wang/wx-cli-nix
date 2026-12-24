# wx-cli-nix

Standalone Nix flake packaging [`jackwener/wx-cli-again`](https://github.com/jackwener/wx-cli-again) without vendoring upstream source code.

## Outputs

- `packages.<system>.wx-cli` (and `default`): built `wx` binary for `x86_64-linux`, `aarch64-linux`, `aarch64-darwin`, `x86_64-darwin`
- `apps.<system>.default`: runs `wx`
- `formatter.<system>`: `alejandra`

## Usage in another flake

```nix
inputs.wx-cli.url = "github:<you>/wx-cli-nix";
```

Then reference `inputs.wx-cli.packages.${system}.wx-cli` (or install it into `environment.systemPackages` / `home.packages`).

## Updating upstream

```bash
nix flake update wx-cli-again
```

To temporarily follow a PR branch before it merges upstream, override the input URL in `flake.nix` (or pass `--override-input wx-cli-again github:<owner>/wx-cli-again/<branch>`).

## Avoiding local builds with CI caching

Configure the GitHub Actions workflow `.github/workflows/build.yml` with:

- Repository variable: `CACHIX_NAME`
- Repository secret: `CACHIX_AUTH_TOKEN`

Once enabled, CI builds `wx-cli` for `x86_64-linux` and `aarch64-darwin` and pushes to Cachix so local machines download prebuilt binaries instead of compiling OpenSSL/SQLCipher/LTO locally.
