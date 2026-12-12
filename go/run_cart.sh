#!/bin/sh
echo "Running cart $1"
make CART=$1 
tic80 --skip --fs . --cmd "load cart/$1/$1.wasmp & import binary build/$1.wasm & save & run"
