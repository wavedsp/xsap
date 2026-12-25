#!/usr/bin/env bash
# Configures, builds and tests xsap. See ./build.sh --help.
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./build.sh [--clean] [--no-test] [--install] [-D<name>=<value> ...]
  --clean     delete the build folder first
  --no-test   skip the tests
  --install   install after building (asks for the sudo password)
  -D...       passed on to CMake
EOF
}

clean=false
test=true
install=false
options=()
for argument in "$@"; do
    case "$argument" in
        --clean) clean=true ;;
        --no-test) test=false ;;
        --install) install=true ;;
        -D?*) options+=("$argument") ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $argument" >&2; usage >&2; exit 2 ;;
    esac
done

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

install_packages="sudo apt install build-essential cmake pkg-config libgtkmm-4.0-dev libpulse0 libasound2t64"
if ! command -v cmake >/dev/null || ! command -v c++ >/dev/null || ! command -v pkg-config >/dev/null ||
    ! pkg-config --exists gtkmm-4.0; then
    echo "Build packages are missing. Install them with:" >&2
    echo "  $install_packages" >&2
    exit 1
fi

if $clean; then
    rm -rf build
fi
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release "${options[@]}"
cmake --build build -j "$(nproc)"
if $test; then
    ctest --test-dir build --output-on-failure
fi
if $install; then
    sudo cmake --install build
fi
echo "Built $PWD/build/xsap"
