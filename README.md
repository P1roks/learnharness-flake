# learnharness-flake

Nix packaging for [LearnHarness](https://github.com/amosblomqvist/learnharness)
— an agent harness for learning difficult things (AGPL-3.0).

Nothing is built from source: the flake wraps the upstream AppImage from
GitHub Releases with `appimageTools.wrapType2`, which extracts it at build
time and runs it in an FHS sandbox. No FUSE or libfuse2 is involved at
runtime, which also sidesteps the upstream AppImage FUSE issue
(amosblomqvist/learnharness#653).

## Usage

```console
# try it
nix run github:P1roks/learnharness-flake

# or as a flake input
nix profile install github:P1roks/learnharness-flake
```

As an input in your system flake:

```nix
inputs.learnharness-flake.url = "github:P1roks/learnharness-flake";

# then:
environment.systemPackages = [
  learnharness-flake.packages.${pkgs.system}.default
];
```

## Updating

`package.nix` pins `version` + `hash`. The daily `update-pin` workflow
checks upstream releases, refreshes the pin, verifies it with a real
`nix build`, and only then pushes. To update manually:

```console
nix store prefetch-file --hash-type sha256 \
  https://github.com/amosblomqvist/learnharness/releases/download/v<VER>/LearnHarness-<VER>-x86_64.AppImage
# then edit version + hash in package.nix
```

## Notes

- The in-app auto-updater cannot replace files in the Nix store; update by
  bumping this flake's pin instead (turn off "check for updates" in the app
  settings if the banner bothers you).
- x86_64-linux only — the only Linux arch upstream publishes.
