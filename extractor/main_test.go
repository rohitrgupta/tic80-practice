package main

import (
	"bytes"
	"image"
	"image/color"
	"image/draw"
	"image/gif"
	"image/png"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

var (
	red   = color.NRGBA{R: 255, A: 255}
	blue  = color.NRGBA{B: 255, A: 255}
	green = color.NRGBA{G: 128, A: 255}
)

func TestExtractIrregularRegionsAndPack(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 50, 30))
	draw.Draw(img, img.Bounds(), image.NewUniform(green), image.Point{}, draw.Src)
	fill(img, image.Rect(3, 2, 12, 11), red)
	fill(img, image.Rect(19, 3, 28, 12), red) // Duplicate at a different grid offset.
	img.SetNRGBA(35, 18, blue)

	s := sheet{seen: make(map[tile]bool)}
	s.addFrame(img, nil)
	if len(s.tiles) != 5 {
		t.Fatalf("got %d tiles, want 5 (four partial/full red tiles and one blue)", len(s.tiles))
	}
	got := s.image()
	if got.Bounds() != image.Rect(0, 0, 128, 8) {
		t.Fatalf("sheet bounds = %v", got.Bounds())
	}
	for _, tc := range []struct {
		x, y int
		want color.NRGBA
	}{
		{0, 0, red}, {7, 7, red},
		{8, 0, red}, {9, 0, color.NRGBA{}},
		{16, 0, red}, {16, 1, color.NRGBA{}},
		{24, 0, red}, {25, 0, color.NRGBA{}},
		{32, 0, blue}, {33, 0, color.NRGBA{}},
		{127, 7, color.NRGBA{}},
	} {
		if c := got.NRGBAAt(tc.x, tc.y); c != tc.want {
			t.Errorf("pixel (%d,%d) = %v, want %v", tc.x, tc.y, c, tc.want)
		}
	}
}

func TestComponentsKeepDiagonalPixelsButExcludeEnclosedRegions(t *testing.T) {
	img := image.NewNRGBA(image.Rect(10, 20, 22, 32))
	// A blue pixel inside a red ring belongs to a separate component.
	for i := 0; i < 7; i++ {
		img.SetNRGBA(11+i, 21, red)
		img.SetNRGBA(11+i, 27, red)
		img.SetNRGBA(11, 21+i, red)
		img.SetNRGBA(17, 21+i, red)
	}
	img.SetNRGBA(14, 24, blue)
	img.SetNRGBA(18, 28, red) // Diagonally connected to the ring.
	s := sheet{seen: make(map[tile]bool)}
	bg := color.NRGBA{}
	s.addFrame(img, &bg)
	if len(s.tiles) != 2 {
		t.Fatalf("got %d tiles, want 2", len(s.tiles))
	}
	got := s.image()
	if got.NRGBAAt(3, 3).A != 0 || got.NRGBAAt(7, 7) != red || got.NRGBAAt(8, 0) != blue {
		t.Fatal("component isolation, diagonal connectivity, or nonzero source bounds were lost")
	}
}

func TestPackWrapsAndPreservesAlpha(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 60, 3))
	for i := 0; i < 17; i++ {
		img.SetNRGBA(i*3, 1, color.NRGBA{R: uint8(i + 1), A: 128})
	}
	s := sheet{seen: make(map[tile]bool)}
	bg := color.NRGBA{}
	s.addFrame(img, &bg)
	got := s.image()
	if got.Bounds() != image.Rect(0, 0, 128, 16) {
		t.Fatalf("sheet bounds = %v", got.Bounds())
	}
	if c := got.NRGBAAt(0, 8); c != (color.NRGBA{R: 17, A: 128}) {
		t.Fatalf("first tile on second row = %v", c)
	}
}

func TestReadGIFCompositesOffsetsAndDisposal(t *testing.T) {
	palette := color.Palette{color.NRGBA{}, red, blue}
	first := image.NewPaletted(image.Rect(0, 0, 8, 8), palette)
	first.SetColorIndex(1, 1, 1)
	second := image.NewPaletted(image.Rect(2, 1, 3, 2), palette)
	second.SetColorIndex(2, 1, 2)
	third := image.NewPaletted(image.Rect(4, 1, 5, 2), palette)
	third.SetColorIndex(4, 1, 2)
	fourth := image.NewPaletted(image.Rect(6, 1, 7, 2), palette)
	fourth.SetColorIndex(6, 1, 2)
	animation := &gif.GIF{
		Image:    []*image.Paletted{first, second, third, fourth},
		Delay:    []int{1, 1, 1, 1},
		Disposal: []byte{gif.DisposalNone, gif.DisposalPrevious, gif.DisposalBackground, gif.DisposalNone},
		Config:   image.Config{ColorModel: palette, Width: 8, Height: 8},
	}
	var data bytes.Buffer
	if err := gif.EncodeAll(&data, animation); err != nil {
		t.Fatal(err)
	}
	var frames []*image.NRGBA
	count, err := readFrames(&data, func(img image.Image) {
		clone := image.NewNRGBA(img.Bounds())
		draw.Draw(clone, clone.Bounds(), img, img.Bounds().Min, draw.Src)
		frames = append(frames, clone)
	})
	if err != nil || count != 4 {
		t.Fatalf("readFrames() = %d, %v", count, err)
	}
	for i, frame := range frames {
		if frame.NRGBAAt(1, 1) != red {
			t.Errorf("frame %d lost persistent red pixel", i)
		}
	}
	if frames[1].NRGBAAt(2, 1) != blue || frames[2].NRGBAAt(2, 1).A != 0 {
		t.Error("restore-previous disposal failed")
	}
	if frames[2].NRGBAAt(4, 1) != blue || frames[3].NRGBAAt(4, 1).A != 0 || frames[3].NRGBAAt(6, 1) != blue {
		t.Error("restore-background disposal or frame offset failed")
	}

	s := sheet{seen: make(map[tile]bool)}
	bg := color.NRGBA{}
	for _, frame := range frames {
		s.addFrame(frame, &bg)
	}
	// Frame two connects red and blue; later isolated blue pixels deduplicate.
	if len(s.tiles) != 3 {
		t.Errorf("got %d tiles across GIF frames, want 3", len(s.tiles))
	}
}

func TestReadOpaqueGIFUsesLogicalBackground(t *testing.T) {
	palette := color.Palette{green, red, blue, color.Black}
	animation := &gif.GIF{
		Image: []*image.Paletted{
			image.NewPaletted(image.Rect(1, 1, 2, 2), palette),
			image.NewPaletted(image.Rect(3, 1, 4, 2), palette),
		},
		Delay:           []int{1, 1},
		Disposal:        []byte{gif.DisposalBackground, gif.DisposalNone},
		Config:          image.Config{ColorModel: palette, Width: 5, Height: 3},
		BackgroundIndex: 2,
	}
	for _, frame := range animation.Image {
		frame.SetColorIndex(frame.Bounds().Min.X, 1, 1)
	}
	var data bytes.Buffer
	if err := gif.EncodeAll(&data, animation); err != nil {
		t.Fatal(err)
	}
	index := 0
	_, err := readFrames(&data, func(img image.Image) {
		if got := color.NRGBAModel.Convert(img.At(0, 0)); got != blue {
			t.Errorf("canvas background = %v, want blue", got)
		}
		if index == 1 && color.NRGBAModel.Convert(img.At(1, 1)) != blue {
			t.Error("disposed frame was not restored to logical background")
		}
		index++
	})
	if err != nil {
		t.Fatal(err)
	}
}

func TestRunWritesPNGAndProtectsExistingFiles(t *testing.T) {
	dir := t.TempDir()
	input, output := filepath.Join(dir, "source.png"), filepath.Join(dir, "sheet.png")
	img := image.NewNRGBA(image.Rect(0, 0, 20, 20))
	fill(img, image.Rect(3, 3, 11, 11), red)
	var data bytes.Buffer
	if err := png.Encode(&data, img); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(input, data.Bytes(), 0o644); err != nil {
		t.Fatal(err)
	}
	tiles, frames, err := run(input, output, "auto")
	if err != nil || tiles != 1 || frames != 1 {
		t.Fatalf("run() = %d, %d, %v", tiles, frames, err)
	}
	result, err := os.ReadFile(output)
	if err != nil {
		t.Fatal(err)
	}
	decoded, err := png.Decode(bytes.NewReader(result))
	if err != nil || decoded.Bounds() != image.Rect(0, 0, 128, 8) {
		t.Fatalf("output bounds/decode = %v, %v", decoded, err)
	}
	if _, _, err := run(input, output, "auto"); err == nil {
		t.Error("existing output was overwritten")
	}
	if _, _, err := run(input, input, "auto"); err == nil {
		t.Error("source overwrite was allowed")
	}
	original, err := os.ReadFile(input)
	if err != nil || !bytes.Equal(original, data.Bytes()) {
		t.Fatal("source image changed")
	}
}

func TestRunRejectsEmptyCorruptAndInvalidBackground(t *testing.T) {
	dir := t.TempDir()
	input, output := filepath.Join(dir, "source.png"), filepath.Join(dir, "sheet.png")
	for _, tc := range []struct {
		name string
		data []byte
		bg   string
		want string
	}{
		{"unsupported", []byte("not an image"), "auto", "PNG or GIF"},
		{"corrupt PNG", []byte("\x89PNG\r\n\x1a\n"), "auto", "decode"},
		{"corrupt GIF", []byte("GIF89a"), "auto", "decode"},
		{"invalid background", nil, "zzzzzz", "invalid background"},
	} {
		t.Run(tc.name, func(t *testing.T) {
			if err := os.WriteFile(input, tc.data, 0o644); err != nil {
				t.Fatal(err)
			}
			if _, _, err := run(input, output, tc.bg); err == nil || !strings.Contains(err.Error(), tc.want) {
				t.Fatalf("error = %v, want %q", err, tc.want)
			}
		})
	}
	var data bytes.Buffer
	if err := png.Encode(&data, image.NewNRGBA(image.Rect(0, 0, 8, 8))); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(input, data.Bytes(), 0o644); err != nil {
		t.Fatal(err)
	}
	if _, _, err := run(input, output, "auto"); err == nil || !strings.Contains(err.Error(), "no foreground") {
		t.Fatalf("empty image error = %v", err)
	}
	if _, err := os.Stat(output); !os.IsNotExist(err) {
		t.Fatalf("failed extraction created output: %v", err)
	}
}

func TestBackgroundOverride(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 8, 8))
	fill(img, img.Bounds(), green)
	img.SetNRGBA(3, 3, red)
	for _, tc := range []struct {
		background string
		want       color.NRGBA
	}{
		{"auto", red},
		{"#008000", red},
		{"transparent", green},
	} {
		t.Run(tc.background, func(t *testing.T) {
			bg, err := parseBackground(tc.background)
			if err != nil {
				t.Fatal(err)
			}
			s := sheet{seen: make(map[tile]bool)}
			s.addFrame(img, bg)
			if len(s.tiles) != 1 || s.image().NRGBAAt(0, 0) != tc.want {
				t.Errorf("background override produced incorrect tile")
			}
		})
	}
}

func fill(img *image.NRGBA, bounds image.Rectangle, c color.NRGBA) {
	draw.Draw(img, bounds, image.NewUniform(c), image.Point{}, draw.Src)
}
