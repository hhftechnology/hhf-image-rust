#!/bin/sh
set -eu
image=${1:?usage: smoke.sh IMAGE}
test "$(docker image inspect "$image" --format '{{.Config.User}}')" = "1000:1000"
docker run --rm -i --network none --read-only --cap-drop ALL --security-opt no-new-privileges --tmpfs /tmp:rw,exec,nodev,nosuid,mode=1777,size=512m --entrypoint /bin/sh "$image" -s <<'SCRIPT'
set -eu
test "$(id -u):$(id -g)" = 1000:1000
if touch /work/denied; then echo "unexpected root filesystem write" >&2; exit 1; fi
: > /tmp/ok
rustc --version | grep -F "1.101.0"
rustc --version --verbose | grep -F "4fe83d837d4fb63f0c49e9bf5c74ea07cb8ced25"
cargo --version
export CARGO_HOME=/tmp/cargo
mkdir -p /tmp/build/src
cd /tmp/build
printf '%s\n' '[package]' 'name = "hhf-smoke"' 'version = "0.1.0"' 'edition = "2024"' > Cargo.toml
printf '%s\n' 'fn main() { println!("rust-offline-ok"); }' > src/main.rs
cargo generate-lockfile --offline
cargo build --locked --offline
test "$(./target/debug/hhf-smoke)" = rust-offline-ok
echo 'PASS: application function, rootless identity, read-only root, writable tmp'
SCRIPT
