package main

import "cart/tic80"

type TICGuy struct {
	X, Y int32
}

var (
	t            int32
	player       = TICGuy{X: 96, Y: 24}
	bullet       = TICGuy{X: 0, Y: -20}
	transparent0 = []uint8{0}
)

//go:export BOOT
func BOOT() {
	tic80.Init()
}

//go:export TIC
func TIC() {
	update()
	draw()
}

func draw() {
	tic80.Cls(0)
	tic80.Rect(0, 0, 128, 128, 7)
	tic80.Spr(2, player.X, player.Y, tic80.SpriteOptions{
		W:           1,
		H:           1,
		Transparent: transparent0,
		Scale:       1,
	})
	tic80.Spr(16, bullet.X, bullet.Y, tic80.SpriteOptions{
		W:           1,
		H:           1,
		Transparent: transparent0,
		Scale:       1,
	})
}

func update() {
	t++
	if tic80.Btn(tic80.BTN_UP) {
		player.Y--
	}
	if tic80.Btn(tic80.BTN_DOWN) {
		player.Y++
	}
	if tic80.Btn(tic80.BTN_LEFT) {
		player.X--
	}
	if tic80.Btn(tic80.BTN_RIGHT) {
		player.X++
	}
	if tic80.Btnp(tic80.BTN_A) {
		bullet.X = player.X
		bullet.Y = player.Y - 8
	}

	// Update bullet position
	bullet.Y--

	if player.X < 0 {
		player.X = 0
	}
	if player.Y < 0 {
		player.Y = 0
	}
	if player.X > 120 {
		player.X = 120
	}
	if player.Y > 120 {
		player.Y = 120
	}
}
