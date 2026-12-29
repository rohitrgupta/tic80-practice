package main

import (
	"bytes"
	"image"
	"image/color"
	"image/draw"
	"image/png"
	"os"
	"path/filepath"
	"reflect"
	"testing"
)

var (
	red   = color.NRGBA{R: 255, A: 255}
	blue  = color.NRGBA{B: 255, A: 128}
	green = color.NRGBA{G: 128, A: 255}
)

func TestExtractMixedSizes(t *testing.T) {
	img := image.NewNRGBA(image.Rect(10, 20, 100, 60))
	draw.Draw(img, img.Bounds(), image.NewUniform(green), image.Point{}, draw.Src)
	draw.Draw(img, image.Rect(12, 22, 20, 30), image.NewUniform(red), image.Point{}, draw.Src)
	draw.Draw(img, image.Rect(25, 22, 33, 38), image.NewUniform(blue), image.Point{}, draw.Src)
	draw.Draw(img, image.Rect(39, 22, 56, 39), image.NewUniform(red), image.Point{}, draw.Src)
	draw.Draw(img, image.Rect(61, 22, 81, 23), image.NewUniform(red), image.Point{}, draw.Src)
	sprites := extract(img, nil)
	if len(sprites) != 4 {
		t.Fatalf("got %d sprites, want 4", len(sprites))
	}
	for i, want := range []image.Rectangle{
		image.Rect(0, 0, 8, 8), image.Rect(0, 0, 8, 16),
		image.Rect(0, 0, 24, 24), image.Rect(0, 0, 24, 8),
	} {
		if got := sprites[i].pixels.Bounds(); got != want {
			t.Errorf("sprite %d bounds = %v, want %v", i, got, want)
		}
	}
	if got := sprites[1].pixels.NRGBAAt(7, 15); got != blue {
		t.Errorf("partially transparent pixel = %v, want %v", got, blue)
	}
	if sprites[2].pixels.NRGBAAt(16, 16) != red || sprites[2].pixels.NRGBAAt(17, 16).A != 0 || sprites[3].pixels.NRGBAAt(19, 0) != red || sprites[3].pixels.NRGBAAt(20, 0).A != 0 {
		t.Error("sprite pixels or transparent padding were not preserved")
	}
}

func TestExtractIsolatesComponentsAndDeduplicates(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 30, 12))
	for i := 0; i < 7; i++ {
		img.SetNRGBA(1+i, 1, red)
		img.SetNRGBA(1+i, 7, red)
		img.SetNRGBA(1, 1+i, red)
		img.SetNRGBA(7, 1+i, red)
	}
	img.SetNRGBA(4, 4, blue)
	img.SetNRGBA(8, 8, red)
	img.SetNRGBA(15, 1, blue)
	img.SetNRGBA(18, 1, blue)
	bg := color.NRGBA{}
	sprites := extract(img, &bg)
	if len(sprites) != 2 {
		t.Fatalf("got %d sprites, want 2", len(sprites))
	}
	if sprites[0].pixels.NRGBAAt(3, 3).A != 0 || sprites[0].pixels.NRGBAAt(7, 7) != red {
		t.Error("enclosed component was copied or diagonal connection lost")
	}
	if sprites[1].pixels.NRGBAAt(0, 0) != blue {
		t.Error("separate component was lost")
	}
}

func TestExtractRemovesMirrorsButPreservesDifferentSprites(t *testing.T) {
	img := image.NewNRGBA(image.Rect(0, 0, 80, 8))
	// An asymmetric connected sprite with partially transparent pixels.
	points := []struct {
		x, y int
		c    color.NRGBA
	}{{0, 0, red}, {0, 1, blue}, {0, 2, red}, {1, 2, red}, {2, 2, blue}, {3, 2, red}, {4, 2, red}}
	for i := 0; i < 6; i++ {
		for _, p := range points {
			x, y := p.x, p.y
			if i == 1 || i == 3 {
				x = 4 - x
			}
			if i == 2 || i == 3 {
				y = 2 - y
			}
			c := p.c
			if i == 5 && p.x == 0 && p.y == 1 {
				c = red
			}
			img.SetNRGBA(1+i*12+x, 1+y, c)
		}
	}
	bg := color.NRGBA{}
	sprites := extract(img, &bg)
	if len(sprites) != 2 {
		t.Fatalf("got %d sprites, want 2 (one representative and one different sprite)", len(sprites))
	}
	if sprites[0].pixels.NRGBAAt(0, 1) != blue || sprites[1].pixels.NRGBAAt(0, 1) != red {
		t.Error("first orientation or distinct color variation was not preserved")
	}
}

func TestExtractMapGridMirrorsAndPadding(t *testing.T) {
	img := image.NewNRGBA(image.Rect(10, 20, 43, 31))
	draw.Draw(img, img.Bounds(), image.NewUniform(green), image.Point{}, draw.Src)
	for i := 0; i < 4; i++ {
		tile := image.Rect(10+i*8, 20, 18+i*8, 28)
		draw.Draw(img, tile, image.NewUniform(red), image.Point{}, draw.Src)
		x, y := 0, 0
		if i == 1 || i == 3 {
			x = 7
		}
		if i == 2 || i == 3 {
			y = 7
		}
		img.SetNRGBA(tile.Min.X+x, tile.Min.Y+y, blue)
	}
	img.SetNRGBA(42, 20, blue)
	img.SetNRGBA(10, 29, red)
	img.SetNRGBA(11, 29, red)
	img.SetNRGBA(20, 29, red)
	img.SetNRGBA(21, 29, red)

	sprites, tileMap := extractMap(img, &green)
	if len(sprites) != 4 {
		t.Fatalf("got %d tiles, want 4 after removing mirrors and blank cells", len(sprites))
	}
	for i, s := range sprites {
		if s.pixels.Bounds() != image.Rect(0, 0, 8, 8) {
			t.Errorf("tile %d bounds = %v, want 8x8", i, s.pixels.Bounds())
		}
	}
	if sprites[0].pixels.NRGBAAt(0, 0) != blue || sprites[0].pixels.NRGBAAt(7, 7) != red {
		t.Error("touching map cells were not extracted independently")
	}
	if sprites[1].pixels.NRGBAAt(0, 0) != blue || sprites[1].pixels.NRGBAAt(1, 0).A != 0 {
		t.Error("partial right edge was not padded transparently")
	}
	if sprites[2].pixels.NRGBAAt(0, 1) != red || sprites[2].pixels.NRGBAAt(0, 3).A != 0 ||
		sprites[3].pixels.NRGBAAt(2, 1) != red || sprites[3].pixels.NRGBAAt(0, 1).A != 0 {
		t.Error("bottom edge padding, background removal, or tile-relative positions were lost")
	}
	want := [][]int{{0, 0, 0, 0, 1}, {2, 3, -1, -1, -1}}
	if !reflect.DeepEqual(tileMap, want) {
		t.Errorf("tile map = %v, want %v", tileMap, want)
	}
}

func TestRunMapMode(t *testing.T) {
	dir := t.TempDir()
	input, output := filepath.Join(dir, "map.png"), filepath.Join(dir, "tiles.png")
	img := image.NewNRGBA(image.Rect(0, 0, 16, 8))
	draw.Draw(img, image.Rect(0, 0, 8, 8), image.NewUniform(red), image.Point{}, draw.Src)
	draw.Draw(img, image.Rect(8, 0, 16, 8), image.NewUniform(blue), image.Point{}, draw.Src)
	var data bytes.Buffer
	if err := png.Encode(&data, img); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(input, data.Bytes(), 0o644); err != nil {
		t.Fatal(err)
	}
	count, err := run(input, output, "transparent", true)
	if err != nil || count != 2 {
		t.Fatalf("run map mode = %d, %v; want 2, nil", count, err)
	}
	file, err := os.Open(output)
	if err != nil {
		t.Fatal(err)
	}
	packed, err := png.Decode(file)
	file.Close()
	if err != nil {
		t.Fatal(err)
	}
	if packed.Bounds() != image.Rect(0, 0, 16, 8) ||
		color.NRGBAModel.Convert(packed.At(0, 0)) != red ||
		color.NRGBAModel.Convert(packed.At(8, 0)) != blue {
		t.Error("map output did not preserve both touching tiles")
	}
	mapData, err := os.ReadFile(filepath.Join(dir, "tiles.txt"))
	if err != nil || string(mapData) != "0 1\n" {
		t.Errorf("map output = %q, %v; want %q", mapData, err, "0 1\n")
	}
	if count, err := run(input, filepath.Join(dir, "filtered.png"), "#ff0000", true); err != nil || count != 1 {
		t.Fatalf("map with one remaining tile = %d, %v; want 1, nil", count, err)
	}
	mapData, err = os.ReadFile(filepath.Join(dir, "filtered.txt"))
	if err != nil || string(mapData) != "-1 0\n" {
		t.Errorf("filtered map = %q, %v; want %q", mapData, err, "-1 0\n")
	}
}

func TestRunMapProtectsExistingTextFile(t *testing.T) {
	dir := t.TempDir()
	input, output := filepath.Join(dir, "input.png"), filepath.Join(dir, "packed.png")
	img := image.NewNRGBA(image.Rect(0, 0, 8, 8))
	img.SetNRGBA(0, 0, red)
	var data bytes.Buffer
	if err := png.Encode(&data, img); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(input, data.Bytes(), 0o644); err != nil {
		t.Fatal(err)
	}
	mapPath := filepath.Join(dir, "packed.txt")
	if err := os.WriteFile(mapPath, []byte("existing"), 0o644); err != nil {
		t.Fatal(err)
	}
	if _, err := run(input, output, "transparent", true); err == nil {
		t.Fatal("existing map output was accepted")
	}
	if _, err := os.Stat(output); !os.IsNotExist(err) {
		t.Errorf("PNG output remains after map creation failure: %v", err)
	}
	if got, err := os.ReadFile(mapPath); err != nil || string(got) != "existing" {
		t.Errorf("existing map = %q, %v", got, err)
	}
}

func TestRunMapTileNumbersAcrossSheetRows(t *testing.T) {
	dir := t.TempDir()
	input, output := filepath.Join(dir, "input.png"), filepath.Join(dir, "packed.png")
	img := image.NewNRGBA(image.Rect(0, 0, 17*unit, unit))
	for i := 0; i < 17; i++ {
		img.SetNRGBA(i*unit, 0, color.NRGBA{R: uint8(i + 1), A: 255})
	}
	file, err := os.Create(input)
	if err != nil {
		t.Fatal(err)
	}
	if err := png.Encode(file, img); err != nil {
		t.Fatal(err)
	}
	if err := file.Close(); err != nil {
		t.Fatal(err)
	}
	if count, err := run(input, output, "transparent", true); err != nil || count != 17 {
		t.Fatalf("run = %d, %v; want 17, nil", count, err)
	}
	mapData, err := os.ReadFile(filepath.Join(dir, "packed.txt"))
	if err != nil || string(mapData) != "0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16\n" {
		t.Fatalf("map output = %q, %v", mapData, err)
	}
	file, err = os.Open(output)
	if err != nil {
		t.Fatal(err)
	}
	packed, err := png.Decode(file)
	file.Close()
	if err != nil {
		t.Fatal(err)
	}
	if packed.Bounds() != image.Rect(0, 0, 16*unit, 2*unit) ||
		color.NRGBAModel.Convert(packed.At(0, unit)) != (color.NRGBA{R: 17, A: 255}) {
		t.Error("tile 16 was not placed at the start of the second sheet row")
	}
}

func TestPackMixedSizesFillsAvailableSlots(t *testing.T) {
	makeSprite := func(size int, c color.NRGBA) sprite {
		img := image.NewNRGBA(image.Rect(0, 0, size, size))
		draw.Draw(img, img.Bounds(), image.NewUniform(c), image.Point{}, draw.Src)
		return sprite{pixels: img}
	}
	sprites := []sprite{makeSprite(8, red), makeSprite(16, blue)}
	for i := 0; i < 14; i++ {
		sprites = append(sprites, makeSprite(8, green))
	}
	got := pack(sprites)
	if got.Bounds() != image.Rect(0, 0, 128, 16) {
		t.Fatalf("sheet bounds = %v, want (0,0)-(128,16)", got.Bounds())
	}
	for _, tc := range []struct {
		x, y int
		want color.NRGBA
	}{
		{0, 0, red}, {8, 0, blue}, {23, 15, blue},
		{24, 0, green}, {120, 0, green}, {0, 8, green},
		{24, 8, color.NRGBA{}},
	} {
		if c := got.NRGBAAt(tc.x, tc.y); c != tc.want {
			t.Errorf("pixel (%d,%d) = %v, want %v", tc.x, tc.y, c, tc.want)
		}
	}
}

func TestPackRectangularAndWideSprites(t *testing.T) {
	makeSprite := func(width, height int, c color.NRGBA) sprite {
		img := image.NewNRGBA(image.Rect(0, 0, width, height))
		draw.Draw(img, img.Bounds(), image.NewUniform(c), image.Point{}, draw.Src)
		return sprite{pixels: img}
	}
	got := pack([]sprite{makeSprite(8, 16, red), makeSprite(24, 8, blue), makeSprite(24, 24, green)})
	if got.Bounds() != image.Rect(0, 0, 56, 24) {
		t.Fatalf("mixed sheet bounds = %v", got.Bounds())
	}
	if got.NRGBAAt(7, 15) != red || got.NRGBAAt(31, 7) != blue || got.NRGBAAt(55, 23) != green || got.NRGBAAt(8, 8).A != 0 {
		t.Error("rectangular slots overlap or have incorrect positions")
	}
	wide := pack([]sprite{makeSprite(136, 8, red), makeSprite(8, 8, blue)})
	if wide.Bounds() != image.Rect(0, 0, 136, 16) || wide.NRGBAAt(135, 0) != red || wide.NRGBAAt(0, 8) != blue {
		t.Error("sprite wider than 128 pixels was not preserved")
	}
}

func TestRunWritesPNGAndProtectsFiles(t *testing.T) {
	dir := t.TempDir()
	input, output := filepath.Join(dir, "source.png"), filepath.Join(dir, "packed.png")
	img := image.NewNRGBA(image.Rect(0, 0, 30, 20))
	img.SetNRGBA(3, 3, red)
	img.SetNRGBA(20, 10, blue)
	var data bytes.Buffer
	if err := png.Encode(&data, img); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(input, data.Bytes(), 0o644); err != nil {
		t.Fatal(err)
	}
	count, err := run(input, output, "auto", false)
	if err != nil || count != 2 {
		t.Fatalf("run() = %d, %v; want 2, nil", count, err)
	}
	result, err := os.Open(output)
	if err != nil {
		t.Fatal(err)
	}
	packed, err := png.Decode(result)
	result.Close()
	if err != nil {
		t.Fatal(err)
	}
	if packed.Bounds() != image.Rect(0, 0, 16, 8) {
		t.Fatalf("output bounds = %v, want (0,0)-(16,8)", packed.Bounds())
	}
	if _, err := run(input, output, "auto", false); err == nil {
		t.Error("existing output was overwritten")
	}
	if _, err := run(input, input, "auto", false); err == nil {
		t.Error("input was overwritten")
	}
	if _, err := run(input, filepath.Join(dir, "invalid.png"), "wrong", false); err == nil {
		t.Error("invalid background was accepted")
	}
	emptyInput := filepath.Join(dir, "empty-input.png")
	var emptyData bytes.Buffer
	if err := png.Encode(&emptyData, image.NewNRGBA(image.Rect(0, 0, 8, 8))); err != nil {
		t.Fatal(err)
	}
	if err := os.WriteFile(emptyInput, emptyData.Bytes(), 0o644); err != nil {
		t.Fatal(err)
	}
	empty := filepath.Join(dir, "empty.png")
	if _, err := run(emptyInput, empty, "auto", false); err == nil {
		t.Error("empty foreground was accepted")
	}
}
