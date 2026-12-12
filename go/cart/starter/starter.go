package main

import "cart/tic80"

type TICGuy struct {
	X, Y int32
}

var (
	t      int32
	player = TICGuy{X: 96, Y: 24}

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
	tic80.Print("HELLO WORLD FROM Rohit Gupta!", 84, 84)
	tic80.Spr(5, player.X, player.Y, tic80.SpriteOptions{
		W:           1,
		H:           1,
		Transparent: transparent0,
		Scale:       2,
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
}
