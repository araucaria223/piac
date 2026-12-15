# Araucaria223's PIaC

Uses [`den`](https://github.com/denful/den), [`flake-parts`](https://github.com/hercules-ci/flake-parts), and [`nix-wrapper-modules`](https://github.com/nix-community/nix-wrapper-modules).

## Architecture

- **Aspects (`den`):** Modules under `modules/` are auto-imported and grouped into composable aspects with typed per-host settings (`modules/_settings-type.nix`).
- **Wrappers (`den.batteries.wrap`):** User applications are packaged directly into derivations (`modules/wrap.nix`).
- **Quirks (`modules/quirks.nix`):**
  - `integrations`: Wrappers emit configuration fragments for other wrappers (keybinds, startup commands, window rules, ...).
  - `persist`: Aspects declare required system and user paths, which `impermanence` aggregates and mounts (`modules/features/impermanence/collect.nix`).
- **Theming (`basix`):** A global Base16 theme slug (`modules/theme.nix`) propagates color palettes across wrapped applications.
- **Input Pinning (`tack`):** Dependencies are managed and pinned in `.tack/pins.toml`.

## Repository Layout

- `.github/workflows/` — Generated GitHub Actions CI workflows.
- `.tack/` — Flake input pins (`pins.toml`).
- `modules/apps/` — Wrapped user applications and desktop components.
- `modules/features/` — System services, impermanence, security, and hardware modules.
- `modules/hosts/` — Host definitions (`lookfar` and the `installer` live ISO).
- `modules/users/` — User profiles (`araucaria`).
- `modules/*.nix` — Core flake wiring, wrapper batteries, theming, CI checks, diagram generators, and formatters.

## Usage

### Build & Deploy

```sh
# Rebuild and switch using the pre-configured nh wrapper
nh os switch

# Test configuration without creating a boot entry
nh os test

# Build the custom installer ISO
nix build .#nixosConfigurations.installer.config.system.build.isoImage

# Boot a QEMU VM of 'lookfar' with Disko partitioning
nix run .#nixosConfigurations.lookfar.config.system.build.vmWithDisko
```

### Development & CI

A devShell output is provided for the pre-commit hooks.

```sh
# Format repository
nix fmt

# Run flake checks (host builds & CI workflow freshness)
nix flake check

# Regenerate .github/workflows/ci.yml from modules/ci.nix
nix run .#generate-workflows

# Export a Mermaid diagram of host aspects
nix eval --raw .#diagrams.lookfar-aspects > lookfar-aspects.mmd
```
