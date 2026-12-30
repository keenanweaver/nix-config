host := `hostname`
flake := justfile_directory()
pins := env_var('HOME') + "/.local/state/nix-config/pins"

# `just` with no args lists recipes
default:
    @just --list

# patched pins are built per machine; this checkout is shared over NFS
_materialize:
    @nix-build .tack -A _patched -o .tack/patched-{{ host }} >/dev/null

# ══ 1) check / lint ═════════════════════════════════════════
check: _materialize
    nix flake check --log-format internal-json -v |& nom --json

eval: _materialize
    nix build --dry-run .#nixosConfigurations.{{ host }}.config.system.build.toplevel

# ══ 2) fix (autofix + format) ═══════════════════════════════
fix: _materialize
    nix fmt

# ══ 3) pre-rebuild maintenance ══════════════════════════════
pre: _materialize
    git add flake.nix flake.lock .tack
    # new files are invisible to the flake until git tracks them
    git add -N modules pkgs assets

hooks: _materialize
    nix develop -c pre-commit run --all-files

# ══ 4) iteration / dev feedback ══════════════════════════════
# quick build, just to see whether it compiles (leaves ./result)
build: _materialize
    nh os build . -H {{ host }}

# try the configuration without committing to it as the boot entry
test: _materialize
    nh os test . -H {{ host }}

diff: _materialize
    nh os build . -H {{ host }} -o result
    nvd diff /run/current-system result

repl: _materialize
    nix repl .#nixosConfigurations.{{ host }}

# ══ 5) build for next boot ══════════════════════════════════
boot: pre
    nh os boot . -H {{ host }}

# ══ 6) build + switch now ═══════════════════════════════════
switch: pre
    nh os switch . -H {{ host }}

# ══ 7) update inputs, then boot / switch ════════════════════
update: pre _lock
    nix flake check --log-format internal-json -v |& nom --json

# dependencies run once per invocation, so `pre` is not repeated
update-boot: update boot

update-switch: update switch

# Apply nixpkgs patch list edits and new PR commits; of the inputs, only nixpkgs is updated
update-patches: pre (_lock "nixpkgs")

# PRs saved as no-notes-<number>.patch leave out release notes, which rarely apply to nixos-unstable
[positional-arguments]
[script('bash')]
_lock *pins:
    set -euo pipefail
    shopt -s nullglob
    lock=$(nix build --no-link --print-out-paths .#write-lock)
    patches=(.tack/patches/nixpkgs/no-notes-*.patch)
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    for patch in "${patches[@]}"; do
        pr=${patch##*/no-notes-}
        pr=${pr%.patch}
        curl -fsSL "https://github.com/NixOS/nixpkgs/pull/$pr.diff" |
            awk '/^diff --git /{ keep = !/\/release-notes\// } keep' > "$tmp/${patch##*/}"
        [ -s "$tmp/${patch##*/}" ] || { echo "PR $pr: empty diff" >&2; exit 1; }
    done
    for patch in "${patches[@]}"; do cat "$tmp/${patch##*/}" > "$patch"; done
    "$lock/bin/write-lock" --refresh-patches "$@" || {
        nix build --no-link .#write-lock 2>/dev/null || git restore -- .tack
        exit 1
    }
    git add .tack

# ══ 8) maintenance ═══════════════════════════════════════════
clean:
    nh clean all --keep 3 --keep-since 14d

# ══ Local packages ═══════════════════════════════════════════
# Update every local package in ./pkgs to its latest upstream version
update-pkgs: _materialize
    for dir in pkgs/*/; do \
        name="$(basename "$dir")"; \
        [ -f "${dir}package.nix" ] || continue; \
        grep -q "updateScript" "${dir}package.nix" || { echo "-- $name has no updateScript, skipping"; continue; }; \
        echo "==> updating $name"; \
        nix-update --flake --use-update-script "$name" || echo "!! $name failed to update"; \
    done
    git add pkgs

# Update a single local package in ./pkgs
update-pkg name version="stable": _materialize
    if grep -q "updateScript" "pkgs/{{ name }}/package.nix"; then \
        nix-update --flake --use-update-script {{ name }}; \
    else \
        nix-update --flake --version={{ version }} {{ name }}; \
    fi
    git add pkgs/{{ name }}

# ══ Git ══════════════════════════════════════════════════════
# Push the current branch to both remotes
[positional-arguments]
[script('bash')]
push *args:
    set -euo pipefail
    b=$(git symbolic-ref --short HEAD)
    git push origin "$b:$b" "$@"
    git push tangled "$b:$b" --no-verify "$@"

# Push after rewriting history
[positional-arguments]
[script('bash')]
push-force *args:
    just push --force-with-lease --force-if-includes "$@"

# ══ Secrets ═════════════════════════════════════════════════
sops-edit file:
    sops assets/secrets/{{ file }}

sops-rekey:
    find assets/secrets -name '*.yaml' -exec sops updatekeys {} \;

# ══ Host provisioning / deployment ══════════════════════════
# List disk IDs on remote target
disk-id target:
    ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no {{ target }} -- ls /dev/disk/by-id/

# Create host directories
init-host host:
    mkdir -p modules/hosts/{{ host }} assets/hosts/{{ host }}

# Generate SSH host key for a new host
gen-host-key host:
    mkdir -p /tmp/extra-files/{{ host }}/persist/etc/ssh
    ssh-keygen -t ed25519 -f /tmp/extra-files/{{ host }}/persist/etc/ssh/ssh_host_ed25519_key -N "" -C "root@{{ host }}"
    mkdir -p assets/hosts/{{ host }}
    cp /tmp/extra-files/{{ host }}/persist/etc/ssh/ssh_host_ed25519_key.pub assets/hosts/{{ host }}/

# Generate secure boot signing keys
gen-sbctl-keys host:
    mkdir -p /tmp/extra-files/{{ host }}/persist/var/lib/sbctl
    sbctl create-keys --disable-landlock --export /tmp/extra-files/{{ host }}/persist/var/lib/sbctl/keys --database-path /tmp/extra-files/{{ host }}/persist/var/lib/sbctl/GUID

# Show age key derived from host SSH key (→ add to .sops.yaml, then sops-rekey)
age-key host:
    cat assets/hosts/{{ host }}/ssh_host_ed25519_key.pub | ssh-to-age

# Deploy a host using nixos-anywhere.
# The disk-encryption-keys loop is a no-op on hosts without LUKS (glob finds nothing).
[script('bash')]
deploy host target: _materialize
    args=(--generate-hardware-config nixos-facter assets/hosts/{{ host }}/facter.json --flake .#{{ host }} --extra-files /tmp/extra-files/{{ host }})
    for key in /tmp/extra-files/{{ host }}/persist/secrets/*.key; do
        [ -f "$key" ] && args+=(--disk-encryption-keys "${key#/tmp/extra-files/{{ host }}}" "$key")
    done
    args+=({{ target }})
    nix run github:nix-community/nixos-anywhere -- "${args[@]}"

sd-image host: _materialize
    nix build .#nixosConfigurations.{{ host }}.config.system.build.sdImage --print-out-paths

# Flash a Pi image to `device` and copy the gen-host-key SSH key onto it (keeps the key out of the Nix store)
[script('bash')]
sd-flash host device: _materialize
    set -euo pipefail
    keydir=/tmp/extra-files/{{ host }}/persist/etc/ssh
    [ -f "$keydir/ssh_host_ed25519_key" ] || { echo "missing $keydir; run: just gen-host-key {{ host }}" >&2; exit 1; }
    image=$(nix build .#nixosConfigurations.{{ host }}.config.system.build.sdImage --no-link --print-out-paths)
    zstd -d --stdout "$image"/sd-image/*.img.zst | sudo dd of={{ device }} bs=4M status=progress conv=fsync
    sudo blockdev --rereadpt {{ device }} && sudo udevadm settle
    root=$(lsblk -lnpo NAME,LABEL {{ device }} | awk '$2 == "NIXOS_SD" { print $1 }')
    [ -n "$root" ] || { echo "no NIXOS_SD partition found on {{ device }}" >&2; exit 1; }
    mnt=$(mktemp -d)
    sudo mount "$root" "$mnt"
    trap 'sudo umount "$mnt"; rmdir "$mnt"' EXIT
    sudo install -Dm600 "$keydir/ssh_host_ed25519_key" "$mnt/persist/etc/ssh/ssh_host_ed25519_key"
    sudo install -Dm644 "$keydir/ssh_host_ed25519_key.pub" "$mnt/persist/etc/ssh/ssh_host_ed25519_key.pub"

facter host target:
    ssh -t {{ target }} -- sudo nix run github:numtide/nixos-facter -- -o /tmp/facter.json '&&' sudo chmod 644 /tmp/facter.json
    scp {{ target }}:/tmp/facter.json assets/hosts/{{ host }}/facter.json

# Clean up temporary key material
clean-keys:
    rm -rf /tmp/extra-files

# Update a deployed (remote) host — distinct from local `update-switch`
deploy-update host target: _materialize
    mkdir -p {{ pins }}
    NIX_SSHOPTS="-p $(nix eval --raw .#nixosConfigurations.{{ host }}.config.services.openssh.ports --apply 'ports: toString (builtins.head ports)')" \
      nh os boot . -H {{ host }} --target-host {{ target }} -o {{ pins }}/{{ host }}
