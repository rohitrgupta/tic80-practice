package main

import (
	"bufio"
	"bytes"
	"fmt"
	"image"
	"image/color"
	"image/png"
	"io"
	"os"
	"path/filepath"
	"strings"
)

const (
	p8ImageWidth  = 128
	p8ImageHeight = 128
	tileSize      = 8
	tilesPerRow   = p8ImageWidth / tileSize
)

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintf(os.Stderr, "Usage: %s <name.p8>\n", os.Args[0])
		os.Exit(2)
	}

	if err := run(os.Args[1]); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}

func run(inputPath string) error {
	input, err := os.Open(inputPath)
	if err != nil {
		return fmt.Errorf("open %q: %w", inputPath, err)
	}
	defer input.Close()

	pixels, err := readGFX(input)
	if err != nil {
		return fmt.Errorf("convert %q: %w", inputPath, err)
	}

	extension := filepath.Ext(inputPath)
	if !strings.EqualFold(extension, ".p8") {
		return fmt.Errorf("input %q must have a .p8 extension", inputPath)
	}
	basePath := strings.TrimSuffix(inputPath, extension)
	textPath := basePath + ".txt"
	pngPath := basePath + ".png"

	if err := os.WriteFile(textPath, convertPixels(pixels), 0o644); err != nil {
		return fmt.Errorf("write %q: %w", textPath, err)
	}

	pngData, err := encodePNG(pixels)
	if err != nil {
		return fmt.Errorf("encode %q: %w", pngPath, err)
	}
	if err := os.WriteFile(pngPath, pngData, 0o644); err != nil {
		return fmt.Errorf("write %q: %w", pngPath, err)
	}

	return nil
}

func convert(input io.Reader) ([]byte, error) {
	pixels, err := readGFX(input)
	if err != nil {
		return nil, err
	}

	return convertPixels(pixels), nil
}

func convertPixels(pixels []byte) []byte {
	var output bytes.Buffer
	output.WriteString("<TILES>\n")

	for tileY := 0; tileY < p8ImageHeight/tileSize; tileY++ {
		for tileX := 0; tileX < tilesPerRow; tileX++ {
			tileIndex := tileY*tilesPerRow + tileX
			fmt.Fprintf(&output, "%03d:", tileIndex)

			for pixelY := 0; pixelY < tileSize; pixelY++ {
				row := tileY*tileSize + pixelY
				start := row*p8ImageWidth + tileX*tileSize
				output.Write(pixels[start : start+tileSize])
			}

			output.WriteByte('\n')
		}
	}

	output.WriteString("</TILES>\n")
	return output.Bytes()
}

func encodePNG(pixels []byte) ([]byte, error) {
	palette := color.Palette{
		color.RGBA{R: 0x00, G: 0x00, B: 0x00, A: 0xff},
		color.RGBA{R: 0x1d, G: 0x2b, B: 0x53, A: 0xff},
		color.RGBA{R: 0x7e, G: 0x25, B: 0x53, A: 0xff},
		color.RGBA{R: 0x00, G: 0x87, B: 0x51, A: 0xff},
		color.RGBA{R: 0xab, G: 0x52, B: 0x36, A: 0xff},
		color.RGBA{R: 0x5f, G: 0x57, B: 0x4f, A: 0xff},
		color.RGBA{R: 0xc2, G: 0xc3, B: 0xc7, A: 0xff},
		color.RGBA{R: 0xff, G: 0xf1, B: 0xe8, A: 0xff},
		color.RGBA{R: 0xff, G: 0x00, B: 0x4d, A: 0xff},
		color.RGBA{R: 0xff, G: 0xa3, B: 0x00, A: 0xff},
		color.RGBA{R: 0xff, G: 0xec, B: 0x27, A: 0xff},
		color.RGBA{R: 0x00, G: 0xe4, B: 0x36, A: 0xff},
		color.RGBA{R: 0x29, G: 0xad, B: 0xff, A: 0xff},
		color.RGBA{R: 0x83, G: 0x76, B: 0x9c, A: 0xff},
		color.RGBA{R: 0xff, G: 0x77, B: 0xa8, A: 0xff},
		color.RGBA{R: 0xff, G: 0xcc, B: 0xaa, A: 0xff},
	}
	img := image.NewPaletted(image.Rect(0, 0, p8ImageWidth, p8ImageHeight), palette)

	for i, pixel := range pixels {
		switch {
		case pixel >= '0' && pixel <= '9':
			img.Pix[i] = pixel - '0'
		case pixel >= 'a' && pixel <= 'f':
			img.Pix[i] = pixel - 'a' + 10
		default:
			return nil, fmt.Errorf("pixel %d is not a lowercase hex digit", i)
		}
	}

	var output bytes.Buffer
	if err := png.Encode(&output, img); err != nil {
		return nil, err
	}
	return output.Bytes(), nil
}

func readGFX(input io.Reader) ([]byte, error) {
	scanner := bufio.NewScanner(input)
	scanner.Buffer(make([]byte, 256), 1024*1024)

	inGFX := false
	pixels := make([]byte, 0, p8ImageWidth*p8ImageHeight)
	row := 0

	for scanner.Scan() {
		line := strings.TrimSpace(scanner.Text())
		if !inGFX {
			if line == "__gfx__" {
				inGFX = true
			}
			continue
		}

		if strings.HasPrefix(line, "__") && strings.HasSuffix(line, "__") {
			break
		}
		if line == "" {
			continue
		}
		if row >= p8ImageHeight {
			return nil, fmt.Errorf("__gfx__ contains more than %d rows", p8ImageHeight)
		}
		if len(line) != p8ImageWidth {
			return nil, fmt.Errorf("__gfx__ row %d has width %d; want %d", row+1, len(line), p8ImageWidth)
		}
		for column, pixel := range []byte(line) {
			switch {
			case pixel >= '0' && pixel <= '9':
			case pixel >= 'a' && pixel <= 'f':
			case pixel >= 'A' && pixel <= 'F':
				pixel += 'a' - 'A'
			default:
				return nil, fmt.Errorf("__gfx__ row %d, column %d contains non-hex pixel %q", row+1, column+1, pixel)
			}
			pixels = append(pixels, pixel)
		}
		row++
	}

	if err := scanner.Err(); err != nil {
		return nil, fmt.Errorf("read input: %w", err)
	}
	if !inGFX {
		return nil, fmt.Errorf("missing __gfx__ section")
	}
	if row != p8ImageHeight {
		return nil, fmt.Errorf("__gfx__ contains %d rows; want %d", row, p8ImageHeight)
	}

	return pixels, nil
}
