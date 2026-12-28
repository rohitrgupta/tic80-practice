package main

import (
	"bufio"
	"errors"
	"flag"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"image/gif"
	"image/png"
	"io"
	"os"
	"path/filepath"
	"strconv"
	"strings"
)

const (
	tileSize     = 8
	tilesPerRow  = 16
	bytesPerTile = tileSize * tileSize * 4
)

type tile [bytesPerTile]byte

type sheet struct {
	tiles []tile
	seen  map[tile]bool
}

func main() {
	output := flag.String("o", "", "output PNG (default: <input>_sprites.png)")
	background := flag.String("background", "auto", "background: auto, transparent, or #RRGGBB")
	flag.Usage = func() {
		fmt.Fprintf(flag.CommandLine.Output(), "Usage: %s [flags] <image.png|image.gif>\n", os.Args[0])
		flag.PrintDefaults()
	}
	flag.Parse()
	if flag.NArg() != 1 {
		flag.Usage()
		os.Exit(2)
	}
	input := flag.Arg(0)
	if *output == "" {
		*output = strings.TrimSuffix(input, filepath.Ext(input)) + "_sprites.png"
	}
	tiles, frames, err := run(input, *output, *background)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	fmt.Printf("Extracted %d unique tiles from %d frame(s) to %s\n", tiles, frames, *output)
}

func run(inputPath, outputPath, background string) (int, int, error) {
	bg, err := parseBackground(background)
	if err != nil {
		return 0, 0, err
	}
	input, err := os.Open(inputPath)
	if err != nil {
		return 0, 0, fmt.Errorf("open input: %w", err)
	}
	defer input.Close()

	s := sheet{seen: make(map[tile]bool)}
	frames, err := readFrames(input, func(img image.Image) {
		s.addFrame(img, bg)
	})
	if err != nil {
		return 0, 0, fmt.Errorf("decode %q: %w", inputPath, err)
	}
	if len(s.tiles) == 0 {
		return 0, frames, fmt.Errorf("no foreground tiles found; try -background transparent or an explicit #RRGGBB color")
	}

	// Exclusive creation protects both the source image and existing output.
	output, err := os.OpenFile(outputPath, os.O_WRONLY|os.O_CREATE|os.O_EXCL, 0o644)
	if err != nil {
		return 0, frames, fmt.Errorf("create output: %w", err)
	}
	encodeErr := png.Encode(output, s.image())
	closeErr := output.Close()
	if err := errors.Join(encodeErr, closeErr); err != nil {
		if removeErr := os.Remove(outputPath); removeErr != nil {
			err = errors.Join(err, fmt.Errorf("remove incomplete output: %w", removeErr))
		}
		return 0, frames, fmt.Errorf("write output: %w", err)
	}
	return len(s.tiles), frames, nil
}

func parseBackground(value string) (*color.NRGBA, error) {
	switch value {
	case "auto":
		return nil, nil
	case "transparent":
		bg := color.NRGBA{}
		return &bg, nil
	}
	hex := strings.TrimPrefix(value, "#")
	if len(hex) == 6 {
		if n, err := strconv.ParseUint(hex, 16, 24); err == nil {
			bg := color.NRGBA{R: uint8(n >> 16), G: uint8(n >> 8), B: uint8(n), A: 255}
			return &bg, nil
		}
	}
	return nil, fmt.Errorf("invalid background %q: use auto, transparent, or #RRGGBB", value)
}

func readFrames(input io.Reader, consume func(image.Image)) (int, error) {
	reader := bufio.NewReader(input)
	header, err := reader.Peek(8)
	if err != nil && err != io.EOF {
		return 0, fmt.Errorf("read header: %w", err)
	}
	if strings.HasPrefix(string(header), "\x89PNG\r\n\x1a\n") {
		img, err := png.Decode(reader)
		if err != nil {
			return 0, err
		}
		consume(img)
		return 1, nil
	}
	if !strings.HasPrefix(string(header), "GIF87a") && !strings.HasPrefix(string(header), "GIF89a") {
		return 0, fmt.Errorf("input must be a PNG or GIF image")
	}
	animation, err := gif.DecodeAll(reader)
	if err != nil {
		return 0, err
	}
	canvas := image.NewNRGBA(image.Rect(0, 0, animation.Config.Width, animation.Config.Height))
	draw.Draw(canvas, canvas.Bounds(), image.NewUniform(gifBackground(animation, animation.Image[0])), image.Point{}, draw.Src)
	for i, frame := range animation.Image {
		disposal := byte(0)
		if i < len(animation.Disposal) {
			disposal = animation.Disposal[i]
		}
		var previous *image.NRGBA
		if disposal == gif.DisposalPrevious {
			previous = image.NewNRGBA(canvas.Bounds())
			draw.Draw(previous, previous.Bounds(), canvas, canvas.Bounds().Min, draw.Src)
		}
		draw.Draw(canvas, frame.Bounds(), frame, frame.Bounds().Min, draw.Over)
		consume(canvas)
		switch disposal {
		case gif.DisposalBackground:
			draw.Draw(canvas, frame.Bounds(), image.NewUniform(gifBackground(animation, frame)), image.Point{}, draw.Src)
		case gif.DisposalPrevious:
			draw.Draw(canvas, canvas.Bounds(), previous, previous.Bounds().Min, draw.Src)
		}
	}
	return len(animation.Image), nil
}

func gifBackground(animation *gif.GIF, frame *image.Paletted) color.Color {
	// Transparent GIFs use a transparent canvas, including for background disposal.
	for _, c := range frame.Palette {
		if _, _, _, a := c.RGBA(); a == 0 {
			return color.NRGBA{}
		}
	}
	if palette, ok := animation.Config.ColorModel.(color.Palette); ok && int(animation.BackgroundIndex) < len(palette) {
		return palette[animation.BackgroundIndex]
	}
	return color.NRGBA{}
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

func (s *sheet) addFrame(source image.Image, background *color.NRGBA) {
	bounds := source.Bounds()
	img := image.NewNRGBA(image.Rect(0, 0, bounds.Dx(), bounds.Dy()))
	draw.Draw(img, img.Bounds(), source, bounds.Min, draw.Src)
	bg := borderBackground(img)
	if background != nil {
		bg = *background
	}
	width, height := img.Bounds().Dx(), img.Bounds().Dy()
	visited := make([]bool, width*height)
	foreground := func(x, y int) bool {
		c := img.NRGBAAt(x, y)
		return c.A != 0 && c != bg
	}
	for y := 0; y < height; y++ {
		for x := 0; x < width; x++ {
			if visited[y*width+x] || !foreground(x, y) {
				continue
			}
			points := []image.Point{{X: x, Y: y}}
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
			s.addRegion(img, region, points)
		}
	}
}

func (s *sheet) addRegion(img *image.NRGBA, bounds image.Rectangle, points []image.Point) {
	columns := (bounds.Dx() + tileSize - 1) / tileSize
	// Only copy this component, not unrelated artwork inside its bounding box.
	tiles := make(map[int]tile)
	for _, p := range points {
		x, y := p.X-bounds.Min.X, p.Y-bounds.Min.Y
		index := (y/tileSize)*columns + x/tileSize
		t := tiles[index]
		offset := ((y%tileSize)*tileSize + x%tileSize) * 4
		c := img.NRGBAAt(p.X, p.Y)
		t[offset], t[offset+1], t[offset+2], t[offset+3] = c.R, c.G, c.B, c.A
		tiles[index] = t
	}
	rows := (bounds.Dy() + tileSize - 1) / tileSize
	for index := 0; index < rows*columns; index++ {
		t, exists := tiles[index]
		if exists && !s.seen[t] {
			s.seen[t] = true
			s.tiles = append(s.tiles, t)
		}
	}
}

func (s *sheet) image() *image.NRGBA {
	rows := (len(s.tiles) + tilesPerRow - 1) / tilesPerRow
	img := image.NewNRGBA(image.Rect(0, 0, tilesPerRow*tileSize, rows*tileSize))
	for i, t := range s.tiles {
		x, y := (i%tilesPerRow)*tileSize, (i/tilesPerRow)*tileSize
		for row := 0; row < tileSize; row++ {
			offset := img.PixOffset(x, y+row)
			copy(img.Pix[offset:offset+tileSize*4], t[row*tileSize*4:(row+1)*tileSize*4])
		}
	}
	return img
}
