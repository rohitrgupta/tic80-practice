package main

import (
	"errors"
	"flag"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"image/png"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

const (
	unit       = 8
	sheetCells = 16
)

type sprite struct {
	pixels *image.NRGBA
}

type spriteKey struct {
	width, height int
	pixels        string
}

func main() {
	output := flag.String("o", "", "output PNG (default: <input>_compact.png)")
	background := flag.String("background", "auto", "background: auto, transparent, or #RRGGBB")
	mapMode := flag.Bool("map", false, "extract tiles from an 8x8 map grid")
	flag.Usage = func() {
		fmt.Fprintf(flag.CommandLine.Output(), "Usage: %s [flags] <image.png>\n", os.Args[0])
		flag.PrintDefaults()
	}
	flag.Parse()
	if flag.NArg() != 1 {
		flag.Usage()
		os.Exit(2)
	}
	input := flag.Arg(0)
	if *output == "" {
		*output = strings.TrimSuffix(input, filepath.Ext(input)) + "_compact.png"
	}
	count, err := run(input, *output, *background, *mapMode)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	kind := "sprites"
	if *mapMode {
		kind = "tiles"
	}
	fmt.Printf("Packed %d %s into %s\n", count, kind, *output)
	if *mapMode {
		fmt.Printf("Wrote tile map to %s\n", mapOutputPath(*output))
	}
}

func mapOutputPath(outputPath string) string {
	return strings.TrimSuffix(outputPath, filepath.Ext(outputPath)) + ".txt"
}

func run(inputPath, outputPath, background string, mapMode bool) (int, error) {
	bg, err := parseBackground(background)
	if err != nil {
		return 0, err
	}
	input, err := os.Open(inputPath)
	if err != nil {
		return 0, fmt.Errorf("open input: %w", err)
	}
	img, decodeErr := png.Decode(input)
	closeErr := input.Close()
	if err := errors.Join(decodeErr, closeErr); err != nil {
		return 0, fmt.Errorf("read input: %w", err)
	}
	var sprites []sprite
	var tileMap [][]int
	if mapMode {
		sprites, tileMap = extractMap(img, bg)
	} else {
		sprites = extract(img, bg)
	}
	if len(sprites) == 0 {
		return 0, errors.New("no foreground sprites found; check -background")
	}
	output, err := os.OpenFile(outputPath, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o644)
	if err != nil {
		return 0, fmt.Errorf("create output: %w", err)
	}
	encodeErr := png.Encode(output, pack(sprites))
	closeErr = output.Close()
	if err := errors.Join(encodeErr, closeErr); err != nil {
		if removeErr := os.Remove(outputPath); removeErr != nil {
			err = errors.Join(err, fmt.Errorf("remove incomplete output: %w", removeErr))
		}
		return 0, fmt.Errorf("write output: %w", err)
	}
	if mapMode {
		mapPath := mapOutputPath(outputPath)
		mapFile, err := os.OpenFile(mapPath, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o644)
		if err != nil {
			if removeErr := os.Remove(outputPath); removeErr != nil {
				err = errors.Join(err, fmt.Errorf("remove output: %w", removeErr))
			}
			return 0, fmt.Errorf("create map output: %w", err)
		}
		var text strings.Builder
		for _, row := range tileMap {
			for x, index := range row {
				if x > 0 {
					text.WriteByte(' ')
				}
				fmt.Fprint(&text, index)
			}
			text.WriteByte('\n')
		}
		_, writeErr := mapFile.WriteString(text.String())
		closeErr := mapFile.Close()
		if err := errors.Join(writeErr, closeErr); err != nil {
			for _, path := range []string{mapPath, outputPath} {
				if removeErr := os.Remove(path); removeErr != nil {
					err = errors.Join(err, fmt.Errorf("remove incomplete output %s: %w", path, removeErr))
				}
			}
			return 0, fmt.Errorf("write map output: %w", err)
		}
	}
	return len(sprites), nil
}

func parseBackground(value string) (*color.NRGBA, error) {
	switch value {
	case "auto":
		return nil, nil
	case "transparent":
		return &color.NRGBA{}, nil
	}
	hex := strings.TrimPrefix(value, "#")
	if len(hex) == 6 {
		if n, err := strconv.ParseUint(hex, 16, 24); err == nil {
			return &color.NRGBA{R: uint8(n >> 16), G: uint8(n >> 8), B: uint8(n), A: 255}, nil
		}
	}
	return nil, fmt.Errorf("invalid background %q: use auto, transparent, or #RRGGBB", value)
}

func borderBackground(img *image.NRGBA) color.NRGBA {
	counts := make(map[color.NRGBA]int)
	var best color.NRGBA
	maxCount := 0
	bounds := img.Bounds()
	for y := bounds.Min.Y; y < bounds.Max.Y; y++ {
		for x := bounds.Min.X; x < bounds.Max.X; x++ {
			if x != bounds.Min.X && x != bounds.Max.X-1 && y != bounds.Min.Y && y != bounds.Max.Y-1 {
				continue
			}
			c := img.NRGBAAt(x, y)
			if c.A == 0 {
				c = color.NRGBA{}
			}
			counts[c]++
			if counts[c] > maxCount {
				best, maxCount = c, counts[c]
			}
		}
	}
	return best
}

func imageAndBackground(source image.Image, background *color.NRGBA) (*image.NRGBA, color.NRGBA) {
	bounds := source.Bounds()
	img := image.NewNRGBA(image.Rect(0, 0, bounds.Dx(), bounds.Dy()))
	draw.Draw(img, img.Bounds(), source, bounds.Min, draw.Src)
	bg := borderBackground(img)
	if background != nil {
		bg = *background
	}
	return img, bg
}

func extractMap(source image.Image, background *color.NRGBA) ([]sprite, [][]int) {
	img, bg := imageAndBackground(source, background)
	bounds := img.Bounds()
	var sprites []sprite
	var tileMap [][]int
	seen := make(map[spriteKey]int)
	for y := 0; y < bounds.Dy(); y += unit {
		var row []int
		for x := 0; x < bounds.Dx(); x += unit {
			tile := image.NewNRGBA(image.Rect(0, 0, unit, unit))
			hasForeground := false
			for ty := 0; ty < unit && y+ty < bounds.Dy(); ty++ {
				for tx := 0; tx < unit && x+tx < bounds.Dx(); tx++ {
					c := img.NRGBAAt(x+tx, y+ty)
					if c.A != 0 && c != bg {
						tile.SetNRGBA(tx, ty, c)
						hasForeground = true
					}
				}
			}
			if !hasForeground {
				row = append(row, -1)
				continue
			}
			key := canonicalKey(tile)
			index, ok := seen[key]
			if !ok {
				index = len(sprites)
				seen[key] = index
				sprites = append(sprites, sprite{pixels: tile})
			}
			row = append(row, index)
		}
		tileMap = append(tileMap, row)
	}
	return sprites, tileMap
}

func extract(source image.Image, background *color.NRGBA) []sprite {
	img, bg := imageAndBackground(source, background)
	width, height := img.Bounds().Dx(), img.Bounds().Dy()
	visited := make([]bool, width*height)
	foreground := func(x, y int) bool {
		c := img.NRGBAAt(x, y)
		return c.A != 0 && c != bg
	}
	var sprites []sprite
	seen := make(map[spriteKey]bool)
	for y := 0; y < height; y++ {
		for x := 0; x < width; x++ {
			if visited[y*width+x] || !foreground(x, y) {
				continue
			}
			points := []image.Point{image.Pt(x, y)}
			visited[y*width+x] = true
			region := image.Rect(x, y, x+1, y+1)
			for i := 0; i < len(points); i++ {
				p := points[i]
				region = region.Union(image.Rectangle{Min: p, Max: p.Add(image.Pt(1, 1))})
				for dy := -1; dy <= 1; dy++ {
					for dx := -1; dx <= 1; dx++ {
						nx, ny := p.X+dx, p.Y+dy
						if nx < 0 || nx >= width || ny < 0 || ny >= height || visited[ny*width+nx] || !foreground(nx, ny) {
							continue
						}
						visited[ny*width+nx] = true
						points = append(points, image.Pt(nx, ny))
					}
				}
			}
			regionImage := image.NewNRGBA(image.Rect(0, 0, region.Dx(), region.Dy()))
			for _, p := range points {
				regionImage.SetNRGBA(p.X-region.Min.X, p.Y-region.Min.Y, img.NRGBAAt(p.X, p.Y))
			}
			key := canonicalKey(regionImage)
			if seen[key] {
				continue
			}
			seen[key] = true
			slotWidth := ((region.Dx() + unit - 1) / unit) * unit
			slotHeight := ((region.Dy() + unit - 1) / unit) * unit
			pixels := image.NewNRGBA(image.Rect(0, 0, slotWidth, slotHeight))
			draw.Draw(pixels, regionImage.Bounds(), regionImage, image.Point{}, draw.Src)
			sprites = append(sprites, sprite{pixels: pixels})
		}
	}
	return sprites
}

func canonicalKey(img *image.NRGBA) spriteKey {
	width, height := img.Bounds().Dx(), img.Bounds().Dy()
	var best string
	for flipY := 0; flipY < 2; flipY++ {
		for flipX := 0; flipX < 2; flipX++ {
			pixels := make([]byte, width*height*4)
			for y := 0; y < height; y++ {
				for x := 0; x < width; x++ {
					sourceX, sourceY := x, y
					if flipX != 0 {
						sourceX = width - 1 - x
					}
					if flipY != 0 {
						sourceY = height - 1 - y
					}
					offset := (y*width + x) * 4
					sourceOffset := img.PixOffset(sourceX, sourceY)
					copy(pixels[offset:offset+4], img.Pix[sourceOffset:sourceOffset+4])
				}
			}
			key := string(pixels)
			if flipX == 0 && flipY == 0 || key < best {
				best = key
			}
		}
	}
	return spriteKey{width: width, height: height, pixels: best}
}

func pack(sprites []sprite) *image.NRGBA {
	type placement struct {
		sprite sprite
		x, y   int
	}
	sheetWidth := sheetCells
	for _, s := range sprites {
		if cells := s.pixels.Bounds().Dx() / unit; cells > sheetWidth {
			sheetWidth = cells
		}
	}
	var occupied [][]bool
	var placements []placement
	width := 0
	for _, s := range sprites {
		cellsWide := s.pixels.Bounds().Dx() / unit
		cellsHigh := s.pixels.Bounds().Dy() / unit
		for y := 0; ; y++ {
			for len(occupied) < y+cellsHigh {
				occupied = append(occupied, make([]bool, sheetWidth))
			}
			found := false
			for x := 0; x+cellsWide <= sheetWidth; x++ {
				free := true
				for row := y; row < y+cellsHigh && free; row++ {
					for col := x; col < x+cellsWide; col++ {
						if occupied[row][col] {
							free = false
							break
						}
					}
				}
				if !free {
					continue
				}
				for row := y; row < y+cellsHigh; row++ {
					for col := x; col < x+cellsWide; col++ {
						occupied[row][col] = true
					}
				}
				placements = append(placements, placement{s, x * unit, y * unit})
				if x+cellsWide > width {
					width = x + cellsWide
				}
				found = true
				break
			}
			if found {
				break
			}
		}
	}
	img := image.NewNRGBA(image.Rect(0, 0, width*unit, len(occupied)*unit))
	for _, p := range placements {
		bounds := p.sprite.pixels.Bounds().Add(image.Pt(p.x, p.y))
		draw.Draw(img, bounds, p.sprite.pixels, image.Point{}, draw.Src)
	}
	return img
}
