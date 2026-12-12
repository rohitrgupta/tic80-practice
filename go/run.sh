#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$script_dir"

example=${1:-}

if [ "$#" -gt 1 ]; then
	echo "Usage: $0 [example]" >&2
	exit 2
fi

if [ -n "$example" ]; then
	if [ ! -f "examples/$example/main.go" ]; then
		echo "Unknown example '$example'." >&2
		echo "Available examples:" >&2
		find examples -mindepth 2 -maxdepth 2 -name main.go -printf '  %h\n' |
			sed 's#examples/##' >&2
		exit 1
	fi
	wasm="build/$example.wasm"
	make EXAMPLE="$example"
else
	wasm=build/cart.wasm
	make
fi

tic80 --skip --fs . --cmd "load cart.wasmp & import binary $wasm & save & run"
