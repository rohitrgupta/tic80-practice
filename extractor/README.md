# Sprite extractor

Extract 8x8-pixel tiles from an irregularly arranged PNG or GIF using only the Go
standard library (Go 1.23 or newer).

```sh
cd extractor
go run . "NES - Bomberman - Miscellaneous - General Sprites.png"
go run . -o sprites.png -background '#008000' input.gif
go run . -background transparent input.png
```

Flags must precede the input filename. By default, output is written beside the
input as `<name>_sprites.png`. Existing files are never overwritten.

## Extraction

- `-background auto` (default) chooses the most frequent color along each frame's
  border. Fully transparent pixels are always ignored. Use `transparent` to keep
  every nontransparent pixel, or `#RRGGBB` to remove an exact solid color.
- Foreground pixels touching along edges **or corners** form a connected region.
  Regions are discovered top-to-bottom, left-to-right. Each region is split into
  8x8 tiles starting at its own bounding box's top-left, in row-major order.
- Background pixels become transparent. Partial tiles are padded transparently;
  empty tiles are omitted. Pixel-identical tiles are kept only once, including
  duplicates across regions and animation frames.
- Every GIF frame is composited at its original offset, honoring transparency
  and disposal. All frames contribute to **one** packed PNG, in frame order.
- The output has **16 tiles per row (128 pixels wide)** and enough 8-pixel-high
  rows to fit all unique tiles. Unused slots in the last row are transparent.
  Images with no foreground produce an error instead of an empty sheet.

Detection is based on pixels, not recognition: labels and decorations may be
included, touching sprites merge, and disconnected pieces of a sprite become
separate regions. Background colors used within artwork are also removed.
There is no palette conversion, reconstruction map, or animation timing in the
output. Crop or clean up the source first when these limitations matter.

```sh
go test ./...
```
