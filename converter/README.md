# PICO-8 sprite converter

Convert the 128×128 PICO-8 `__gfx__` image into 256 TIC-80 8×8 tiles and a PNG
image:

```sh
cd converter
go run . outvain.p8
```

The command uses the cart basename to create `outvain.txt` and `outvain.png`.
The text output contains only a `<TILES>` section and can be pasted into a
TIC-80 cart. The PNG uses PICO-8's standard 16-color palette.
