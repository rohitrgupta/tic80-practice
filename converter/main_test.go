package main

import (
	"image"
	"image/color"
	"image/png"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestConvertRearrangesPixelsIntoTiles(t *testing.T) {
	var cart strings.Builder
	cart.WriteString("__gfx__\n")

	for y := 0; y < p8ImageHeight; y++ {
		for x := 0; x < p8ImageWidth; x++ {
			pixel := '0'
			switch {
			case y == 0 && x == 0:
				pixel = '1'
			case y == 7 && x == 7:
				pixel = '2'
			case y == 0 && x == 8:
				pixel = '3'
			case y == 8 && x == 0:
				pixel = '4'
			}
			cart.WriteRune(pixel)
		}
		cart.WriteByte('\n')
	}
	cart.WriteString("__gff__\n")

	output, err := convert(strings.NewReader(cart.String()))
	if err != nil {
		t.Fatalf("convert() error = %v", err)
	}

	lines := strings.Split(string(output), "\n")
	if got, want := lines[0], "<TILES>"; got != want {
		t.Errorf("first line = %q, want %q", got, want)
	}
	if got, want := lines[1], "000:1"+strings.Repeat("0", 62)+"2"; got != want {
		t.Errorf("tile 0 = %q, want %q", got, want)
	}
	if got, want := lines[2], "001:3"+strings.Repeat("0", 63); got != want {
		t.Errorf("tile 1 = %q, want %q", got, want)
	}
	if got, want := lines[17], "016:4"+strings.Repeat("0", 63); got != want {
		t.Errorf("tile 16 = %q, want %q", got, want)
	}
	if got, want := lines[257], "</TILES>"; got != want {
		t.Errorf("last tile section line = %q, want %q", got, want)
	}
}

func TestRunCreatesFilesFromCartName(t *testing.T) {
	dir := t.TempDir()
	cartPath := filepath.Join(dir, "sample.p8")
	var cart strings.Builder
	cart.WriteString("__gfx__\n")
	cart.WriteString("f" + strings.Repeat("0", p8ImageWidth-1) + "\n")
	for y := 1; y < p8ImageHeight; y++ {
		cart.WriteString(strings.Repeat("0", p8ImageWidth) + "\n")
	}
	cart.WriteString("__gff__\n")
	if err := os.WriteFile(cartPath, []byte(cart.String()), 0o644); err != nil {
		t.Fatal(err)
	}

	if err := run(cartPath); err != nil {
		t.Fatalf("run() error = %v", err)
	}

	tiles, err := os.ReadFile(filepath.Join(dir, "sample.txt"))
	if err != nil {
		t.Fatalf("read text output: %v", err)
	}
	if !strings.HasPrefix(string(tiles), "<TILES>\n") {
		t.Errorf("text output does not start with <TILES>: %q", tiles[:20])
	}

	pngFile, err := os.Open(filepath.Join(dir, "sample.png"))
	if err != nil {
		t.Fatalf("open PNG output: %v", err)
	}
	defer pngFile.Close()
	img, err := png.Decode(pngFile)
	if err != nil {
		t.Fatalf("decode PNG output: %v", err)
	}
	wantBounds := image.Rect(0, 0, p8ImageWidth, p8ImageHeight)
	if got := img.Bounds(); got != wantBounds {
		t.Errorf("PNG bounds = %v, want %v", got, wantBounds)
	}
	wantColor := color.NRGBA{R: 0xff, G: 0xcc, B: 0xaa, A: 0xff}
	if got := color.NRGBAModel.Convert(img.At(0, 0)); got != wantColor {
		t.Errorf("PNG first pixel = %v, want %v", got, wantColor)
	}
}

func TestConvertRejectsInvalidGFX(t *testing.T) {
	for _, test := range []struct {
		name string
		cart string
		want string
	}{
		{
			name: "missing section",
			cart: "__lua__\nprint('hello')\n",
			want: "missing __gfx__ section",
		},
		{
			name: "wrong width",
			cart: "__gfx__\n0123\n",
			want: "has width 4; want 128",
		},
		{
			name: "invalid pixel",
			cart: "__gfx__\n" + strings.Repeat("0", 127) + "x\n",
			want: "contains non-hex pixel",
		},
	} {
		t.Run(test.name, func(t *testing.T) {
			_, err := convert(strings.NewReader(test.cart))
			if err == nil {
				t.Fatal("convert() error = nil")
			}
			if !strings.Contains(err.Error(), test.want) {
				t.Errorf("convert() error = %q, want substring %q", err, test.want)
			}
		})
	}
}
