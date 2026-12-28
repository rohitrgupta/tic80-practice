package main

import (
	"cart/tic80"
)

type Player struct {
	X, Y           int32
	SpeedX, SpeedY float32
}

type Star struct {
	X, Y   float32
	SpeedY float32
}

type Bullet struct {
	X, Y        float32
	ToBeRemoved bool
	Sprite      int32
}

type Enemy struct {
	X, Y        float32
	ToBeRemoved bool
	Sprite      int32
	SpeedY      float32
}

func removeFastBullets(slice []Bullet, index int) []Bullet {
	slice[index] = slice[len(slice)-1]
	return slice[:len(slice)-1]
}

func removeFastEnemy(slice []Enemy, index int) []Enemy {
	slice[index] = slice[len(slice)-1]
	return slice[:len(slice)-1]
}

type MODE int

const (
	ModeInit MODE = iota
	ModeWelcome
	ModePlay
	ModeGameOver
)

var (
	seed         uint32 = 0x1EC4B1B7
	mode         MODE   = ModeInit
	t            int32
	player             = Player{X: 64, Y: 100, SpeedX: 0, SpeedY: 0}
	playerHealth       = 3
	playerSprite int32 = 2
	JetFlame     int32 = 6
	GunBlast     int32 = 0
	bullets            = make([]Bullet, 0, 10)
	enemies            = make([]Enemy, 0, 10)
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
	switch mode {
	case ModeInit:
		if mode == ModeInit {
			Init1()
			mode = ModeWelcome // Start with the welcome screen
		}
	case ModeWelcome:
		if tic80.Btnp(tic80.BTN_A) {
			playerHealth = 5
			mode = ModePlay
		}
	case ModePlay:
		update()
	case ModeGameOver:
		if tic80.Btnp(tic80.BTN_A) {
			mode = ModeWelcome
		}
	}

	switch mode {
	case ModeWelcome:
		draw_Welcome() // Implement this function if needed
	case ModePlay:
		draw()
	case ModeGameOver:
		draw_GameOver()
		return
	}
}

func Init1() {
	for i := 0; i < 50; i++ {
		Stars[i] = Star{
			X:      float32(nextRand() % 128),
			Y:      float32(nextRand() % 128),
			SpeedY: float32(nextRand()%128)/128.0 + 0.5,
		}
	}
}

func draw() {
	// tic80.Trace(fmt.Sprintf("%d", t), 10)
	opts := tic80.SpriteOptions{
		W:           1,
		H:           1,
		Transparent: transparent0,
		Scale:       1,
	}
	DrawBackgroung(opts)
	// tic80.Spr(16, bullet.X, bullet.Y, opts)
	for _, bullet := range bullets {
		if bullet.ToBeRemoved {
			continue
		}
		tic80.Spr(16, int32(bullet.X), int32(bullet.Y), opts)
	}
	for _, enemy := range enemies {
		if enemy.ToBeRemoved {
			continue
		}
		tic80.Spr(enemy.Sprite, int32(enemy.X), int32(enemy.Y), opts)
	}

	tic80.Spr(playerSprite, player.X, player.Y, opts)
	tic80.Spr(JetFlame, player.X, player.Y+8, opts)
	if GunBlast > 0 {
		tic80.Circ(player.X+4, player.Y-2, GunBlast, 4)
	}

}

func DrawBackgroung(opts tic80.SpriteOptions) {
	tic80.Cls(0)
	tic80.Rectb(0, 0, 128, 128, 7)
	for _, star := range Stars {
		color := uint8(15)
		if star.SpeedY > .66 {
			color = 14
		}
		if star.SpeedY > 1.33 {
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
}

func draw_Welcome() {
	tic80.Cls(0)
	tic80.Print("Press Z to Start", 40, 60)
}

func draw_GameOver() {
	tic80.Cls(0)
	tic80.Print("Game Over", 40, 60)
}

func update() {
	t++
	newFunction()

	updateEnemies()

	updateBullets()

	if GunBlast > 0 {
		GunBlast--
	}
	JetFlame++
	if JetFlame > 10 {
		JetFlame = 6
	}

	processInput()

	if player.SpeedY != 0 {
		player.Y += int32(player.SpeedY)
	}
	playerSprite = 2
	if player.SpeedX != 0 {
		player.X += int32(player.SpeedX)
		if player.SpeedX < 0 {
			playerSprite = 1
		} else if player.SpeedX > 0 {
			playerSprite = 3
		}
	}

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

func processInput() {
	player.SpeedX = 0
	player.SpeedY = 0
	if tic80.Btn(tic80.BTN_UP) {
		player.SpeedY = -1
	}
	if tic80.Btn(tic80.BTN_DOWN) {
		player.SpeedY = 1
	}
	if tic80.Btn(tic80.BTN_LEFT) {
		player.SpeedX = -1
	}
	if tic80.Btn(tic80.BTN_RIGHT) {
		player.SpeedX = 1
	}
	if tic80.Btnp(tic80.BTN_A) {
		shootBoolet()
	}
	if tic80.Btnp(tic80.BTN_B) {
		playerHealth--
		if playerHealth <= 0 {
			mode = ModeGameOver
		}
	}
}

func shootBoolet() {
	bullets = append(bullets, Bullet{
		X:           float32(player.X),
		Y:           float32(player.Y - 8),
		ToBeRemoved: false,
	})
	GunBlast = 5
}

func updateBullets() {
	for i := len(bullets) - 1; i >= 0; i-- {
		if bullets[i].ToBeRemoved {
			bullets = removeFastBullets(bullets, i)
			i--
		}
	}
	// Update bullet position
	for i := 0; i < len(bullets); i++ {
		bullets[i].Y = bullets[i].Y - 2
		if bullets[i].Y < -10 {
			bullets[i].ToBeRemoved = true
		}
	}
}

func updateEnemies() {
	if len(enemies) == 0 {
		enemies = append(enemies, Enemy{
			X:           float32(nextRand() % 128),
			Y:           0,
			ToBeRemoved: false,
			Sprite:      21,
			SpeedY:      float32(nextRand()%128)/128.0 + 0.5,
		})
	}
	for i := 0; i < len(enemies); i++ {
		enemies[i].Y += enemies[i].SpeedY
		if enemies[i].Y > 128 {
			enemies[i].ToBeRemoved = true
		}
	}

	for i := len(enemies) - 1; i >= 0; i-- {
		if enemies[i].ToBeRemoved {
			enemies = removeFastEnemy(enemies, i)
			i--
		}
	}
}

func newFunction() {
	for i := 0; i < len(Stars); i++ {
		Stars[i].Y += Stars[i].SpeedY
		if Stars[i].Y > 128 {
			Stars[i].Y = 0
			Stars[i].X = float32(nextRand() % 128)
		}
	}
}
