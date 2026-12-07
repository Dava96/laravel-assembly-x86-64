#!/usr/bin/env bash
set -euo pipefail

output=${1:?Usage: scripts/generate.sh OUTPUT_DIRECTORY [UPSTREAM_COMMIT] [RUST_TOOLCHAIN]}
repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
revision=${2:-$(sed -n 's/^Upstream revision: //p' "$repo_root/BUILD.txt")}
toolchain=${3:-$(sed -n 's/^release: //p' "$repo_root/BUILD.txt")}
if [[ ! $revision =~ ^[0-9a-f]{40}$ || -z $toolchain ]]; then
  printf 'Expected a full upstream commit SHA and a Rust toolchain\n' >&2
  exit 1
fi
mkdir -p "$output"
output=$(cd "$output" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT

target=x86_64-unknown-linux-gnu
export LC_ALL=C

git clone --quiet --no-checkout --depth 1 --branch 0.x https://github.com/laravel/rust-framework.git "$scratch/upstream"
cd "$scratch/upstream"
if ! git cat-file -e "$revision^{commit}" 2>/dev/null; then
  git fetch --quiet --depth 1 origin "$revision"
fi
git checkout --quiet --detach "$revision"

mkdir -p "$output/notices"
cp LICENSE.md "$output/LICENSE.md"
cp crates/console/src/console/markup/TAILWIND-LICENSE.txt "$output/notices/"
cp crates/http/src/errors/renderer/*LICENSES.txt "$output/notices/"
cp crates/http/src/errors/renderer/LICENSE.md "$output/notices/ERROR-RENDERER-LICENSE.md"

# Emit assembly for Laravel's runtime crates. Cargo still links proc macros
# for the build host and compiles registry dependencies normally.
cat > "$scratch/emit-assembly" <<'WRAPPER'
#!/usr/bin/env bash
set -euo pipefail
package=${CARGO_PKG_NAME:-}
case "$package" in
  *-macros|*-macro-support) exec "$@" ;;
  laravel-rust|laravel-rust-*) ;;
  *) exec "$@" ;;
esac

out_dir=
suffix=
previous=
for argument in "$@"; do
  [[ $previous != --out-dir ]] || out_dir=$argument
  case "$argument" in
    --out-dir=*) out_dir=${argument#--out-dir=} ;;
    extra-filename=*|--codegen=extra-filename=*) suffix=${argument##*=} ;;
  esac
  previous=$argument
done
test -n "$out_dir" && test -n "$suffix"
"$@" --emit=asm \
  --remap-path-prefix="$FRAMEWORK_SOURCE=laravel-rust-framework" \
  --remap-path-prefix="$CARGO_HOME=/cargo"

# Each runtime crate is named `laravel` in rustc, but Cargo gives it a
# distinct filename suffix and sets CARGO_PKG_NAME to the real package name.
shopt -s nullglob
listings=("$out_dir"/laravel"$suffix"*.s)
test "${#listings[@]}" -gt 0
for listing in "${listings[@]}"; do
  filename=${listing##*/}
  test -s "$listing"
  case "$filename" in
    *.rcgu.s)
      unit=${filename##*-cgu.}
      cp "$listing" "$ASSEMBLY_OUTPUT/$package.${unit%.rcgu.s}.s"
      ;;
    *) cp "$listing" "$ASSEMBLY_OUTPUT/$package.s" ;;
  esac
done
WRAPPER
chmod +x "$scratch/emit-assembly"

export CARGO_HOME="$scratch/cargo"
export CARGO_TARGET_DIR="$scratch/target"
export FRAMEWORK_SOURCE="$PWD"
export ASSEMBLY_OUTPUT="$output/assembly"
export CARGO_PROFILE_RELEASE_OPT_LEVEL=1
export CARGO_INCREMENTAL=0
mkdir -p "$ASSEMBLY_OUTPUT"
RUSTC_WORKSPACE_WRAPPER="$scratch/emit-assembly" \
  cargo +"$toolchain" build --locked --release --target "$target" \
    --package laravel-rust --lib --all-features

shopt -s nullglob
for package in laravel-rust laravel-rust-{cache,client,console,core,database,events,feature,http,notifications,queue,redis,reverb,schedule,search,workflow}; do
  listings=("$ASSEMBLY_OUTPUT"/"$package".s "$ASSEMBLY_OUTPUT"/"$package".[0-9]*.s)
  if [[ ! -s ${listings[0]} && ! -s ${listings[1]:-} ]]; then
    printf 'No assembly generated for %s\n' "$package" >&2
    exit 1
  fi
done

(
  printf 'Upstream revision: %s\nTarget: %s\nFeatures: all\nOptimization level: 1\n\n' "$revision" "$target"
  rustc +"$toolchain" --version --verbose
  printf '\nAssembly SHA-256\n'
  cd "$output"
  sha256sum assembly/*.s
) > "$output/BUILD.txt"

# Preserve the notices shipped with dependencies that Cargo downloaded.
cd "$CARGO_HOME/registry/src"
find . -type f \( -iname 'license*' -o -iname 'licence*' -o -iname 'copying*' -o -iname 'notice*' -o -iname 'copyright*' \) -print0 \
  | sort -z | tar --null --files-from=- --create --gzip --file="$output/notices/dependency-notices.tar.gz"
