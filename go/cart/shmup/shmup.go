package main

import (
	"cart/tic80"
	"fmt"
)

type TICGuy struct {
	X, Y int32
}

type Star struct {
	X, Y  float32
	Speed float32
}

type MODE int

const (
	ModeInit MODE = iota
	ModePlay
)

var (
	seed         uint32 = 0x1EC4B1B7
	mode         MODE   = ModeInit
	t            int32
	player             = TICGuy{X: 64, Y: 100}
	playerHealth       = 3
	playerSprite int32 = 2
	JetFlame     int32 = 6
	GunBlast     int32 = 0
	bullet             = TICGuy{X: 0, Y: -20}
	transparent0       = []uint8{0}
	Stars              = make([]Star, 50)
)

func nextRand() uint32 {
	seed ^= seed << 13
	seed ^= seed >> 17
	seed ^= seed << 5
	return seed
}

//go:export BOOT
func BOOT() {
	tic80.Init()
}

//go:export TIC
func TIC() {
	if mode == ModeInit {
		Init1()
		mode = ModePlay // or any other mode to indicate initialization is done
	}
	update()
	draw()
}

func Init1() {
	for i := 0; i < 50; i++ {
		Stars[i] = Star{
			X:     float32(nextRand() % 128),
			Y:     float32(nextRand() % 128),
			Speed: float32(nextRand()%128)/128.0 + 0.5,
		}
	}
}

func draw() {
	tic80.Trace(fmt.Sprintf("%d", t), 10)
	opts := tic80.SpriteOptions{
		W:           1,
		H:           1,
		Transparent: transparent0,
		Scale:       1,
	}
	tic80.Cls(0)
	tic80.Rectb(0, 0, 128, 128, 7)
	tic80.Print("Draw stars", 10, 10)
	tic80.Pix(20, 20, 7)
	for _, star := range Stars {
		color := uint8(15)
		if star.Speed > .66 {
			color = 14
		}
		if star.Speed > 1.33 {
			color = 13
		}
		tic80.Pix(int32(star.X), int32(star.Y), color)
	}
	for i := 0; i < 5; i++ {
		helthSprite := int32(13)
		if i >= playerHealth {
			helthSprite = 14
		}
		tic80.Spr(helthSprite, int32(i*9)+2, 2, opts)
	}
	tic80.Spr(playerSprite, player.X, player.Y, opts)
	tic80.Spr(JetFlame, player.X, player.Y+8, opts)
	tic80.Spr(16, bullet.X, bullet.Y, opts)
	if GunBlast > 0 {
		tic80.Circ(player.X+4, player.Y-2, GunBlast, 4)
	}
}

func update() {
	t++
	for i := 0; i < len(Stars); i++ {
		Stars[i].Y += Stars[i].Speed
		if Stars[i].Y > 128 {
			Stars[i].Y = 0
			Stars[i].X = float32(nextRand() % 128)
		}
	}

	if GunBlast > 0 {
		GunBlast--
	}
	JetFlame++
	if JetFlame > 10 {
		JetFlame = 6
	}
	playerSprite = 2
	if tic80.Btn(tic80.BTN_UP) {
		player.Y--
	}
	if tic80.Btn(tic80.BTN_DOWN) {
		player.Y++
	}
	if tic80.Btn(tic80.BTN_LEFT) {
		player.X--
		playerSprite = 1
	}
	if tic80.Btn(tic80.BTN_RIGHT) {
		player.X++
		playerSprite = 3
	}
	if tic80.Btnp(tic80.BTN_A) {
		bullet.X = player.X
		bullet.Y = player.Y - 8
		GunBlast = 5
	}
	if tic80.Btnp(tic80.BTN_B) {
		playerHealth--
		if playerHealth < 0 {
			playerHealth = 5
		}
	}

	// Update bullet position
	bullet.Y = bullet.Y - 2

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
