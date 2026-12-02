#!/usr/bin/env bash
set -euo pipefail

output=${1:?Usage: scripts/generate.sh OUTPUT_DIRECTORY}
mkdir -p "$output"
output=$(cd "$output" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

revision=20df5f7f96c9ee43983e887d1261363924e1ddec
target=x86_64-unknown-linux-gnu
toolchain=1.100.1

git clone --quiet --no-checkout --depth 1 --branch 0.x https://github.com/laravel/rust-framework.git "$scratch/upstream"
cd "$scratch/upstream"
if ! git cat-file -e "$revision^{commit}" 2>/dev/null; then
  git fetch --quiet --depth 1 origin "$revision"
fi
git checkout --quiet --detach "$revision"

# Emit assembly for Laravel's runtime crates. Cargo still links proc macros
# for the build host and compiles registry dependencies normally.
cat > "$scratch/emit-assembly" <<'WRAPPER'
#!/usr/bin/env bash
set -euo pipefail
for argument in "$@"; do
  if [[ $argument == proc-macro || $argument == --crate-type=proc-macro ]]; then
    exec "$@"
  fi
done
exec "$@" --emit=asm \
  --remap-path-prefix="$PWD=laravel-rust-framework" \
  --remap-path-prefix="$CARGO_HOME=/cargo"
WRAPPER
chmod +x "$scratch/emit-assembly"

export CARGO_HOME="$scratch/cargo"
export CARGO_TARGET_DIR="$scratch/target"
export CARGO_PROFILE_RELEASE_OPT_LEVEL=1
export CARGO_INCREMENTAL=0
RUSTC_WORKSPACE_WRAPPER="$scratch/emit-assembly" \
  cargo +"$toolchain" build --locked --release --target "$target" \
    --package laravel-rust --lib --all-features

deps="$CARGO_TARGET_DIR/$target/release/deps"
mkdir -p "$output/assembly"
shopt -s nullglob
pattern='^[^-]+-[[:xdigit:]]+(\..+-cgu\.([0-9]+)\.rcgu)?\.s$'
for crate in laravel laravel_rust_{cache,client,console,core,database,events,feature,http,notifications,queue,redis,reverb,schedule,search,workflow}; do
  listings=("$deps"/"$crate"-*.s)
  if (( ${#listings[@]} == 0 )); then
    printf 'No assembly generated for %s\n' "$crate" >&2
    exit 1
  fi
  for listing in "${listings[@]}"; do
    filename=${listing##*/}
    test -s "$listing"
    if [[ ! $filename =~ $pattern ]]; then
      printf 'Unexpected rustc output name %s\n' "$filename" >&2
      exit 1
    fi
    unit=${BASH_REMATCH[2]}
    cp "$listing" "$output/assembly/$crate${unit:+.$unit}.s"
  done
done

{
  printf 'Upstream revision: %s\nTarget: %s\nFeatures: all\nOptimization level: 1\n\n' "$revision" "$target"
  rustc +"$toolchain" --version --verbose
  printf '\nAssembly SHA-256\n'
  cd "$output"
  sha256sum assembly/*.s
} > "$output/BUILD.txt"

# Preserve the notices shipped with dependencies that Cargo downloaded.
cd "$CARGO_HOME/registry/src"
find . -type f \( -iname 'license*' -o -iname 'licence*' -o -iname 'copying*' -o -iname 'notice*' -o -iname 'copyright*' \) -print0 \
  | sort -z | tar --null --files-from=- --create --gzip --file="$output/dependency-notices.tar.gz"
