# Sprite sheet compactor

Pack sprites from a PNG into a smaller, transparent PNG using Go 1.23 or newer:

```sh
cd compactor
go run . NES-1942-Enemies.png
go run . -map NES-SuperMarioBros.-World-1-1.png
go run . -o packed.png -background '#4a5273' input.png
go run . -background transparent input.png
go test ./...
```

Flags must precede the input filename. The default output is
`<input>_compact.png`; existing files are not overwritten.

## Sprite sheets

Foreground pixels touching at edges or corners form a region. Regions are
discovered top-to-bottom, left-to-right. Each region is preserved without
scaling in a slot whose width and height are independently rounded up to
multiples of 8, such as 8×8, 8×16 or 24×24. Remaining space is transparent.
Pixel-identical regions, including horizontal, vertical and combined mirror
images, are deduplicated; the first encountered orientation is kept. Comparison
uses the original foreground bounds before padding, including pixel colors and
alpha.

Output slots are packed on an 8-pixel grid, with no gaps where a slot fits.
The sheet is at most 128 pixels wide unless a sprite itself is wider. The
output is cropped to the occupied grid and unused space is transparent.
There is no reconstruction map.

`-background auto` removes the most frequent border color. Use `transparent`
to keep all nontransparent pixels, or `#RRGGBB` for an exact opaque background
color. Fully transparent pixels are always ignored.

## Maps

Use `-map` for images made of touching 8×8 tiles. It divides the image into
8×8 cells starting at the top-left, in row-major order, rather than detecting
connected regions. Partial cells at the right and bottom edges are padded
transparently. The same background setting applies; cells with no foreground
are omitted, and identical or mirrored cells are deduplicated. Comparison
includes the entire 8×8 cell, so a change in a pixel's position within the
cell is retained unless it is an exact mirror. Only the first orientation is
kept. A text file alongside the output PNG, with the same basename and a
`.txt` extension, contains the original grid as space-separated tile numbers.
Numbers are zero-based, ordered left-to-right and then top-to-bottom in the
packed sheet; `-1` denotes an empty cell. Mirrored cells use the same number
as their first orientation; flip flags are not saved. Neither output file is
overwritten.

## Limitations

Detection cannot recognize sprite boundaries: disconnected pieces become
separate regions, touching sprites merge, and labels can be included. A
background color used inside artwork is also removed. Clean up the input when
these limitations matter. Mixed-size slots may begin at any 8-pixel boundary;
the PNG does not record sprite sizes or positions.
