# Pico-8 Shmup (Lazy Devs) - Learning Checklist

> Goal: Build a complete scrolling shoot-'em-up while learning Pico-8 game architecture, animation, effects, enemies, and progression systems.

---

## Episode 1 - Project Setup

- [ ] Create a new Pico-8 cartridge
- [ ] create main.lua and include it
- [ ] Define `_init()`, `_update()`, and `_draw()`
- [ ] Create player object structure
- [ ] Draw placeholder player sprite
- [ ] Implement basic player movement

- [*] create starter main.go  

---

## Episode 2 - Player Movement

- [ ] Add smooth movement controls      
- [-] Restrict player to screen bounds
- [ ] Tune player speed
- [ ] Verify responsive controls

---

## Episode 3 - Sprites & Polish

- [ ] Create final player sprite
- [ ] Organize sprite sheet

---

## Episode 4 - Shooting

- [ ] Create bullet object
- [ ] Add fire-button support
- [ ] Implement bullet movement
- [ ] Remove bullets when off-screen
- [ ] Add fire-rate limit
- [ ] Test continuous shooting

---

## Episode 5 - Animation

- [ ] Create animation system (ship banking, jet flame animation)
- [ ] Animate player ship
- [ ] Animate gun blast

---

## Episode 6 - Health UI

- [ ] Create health variable
- [ ] Draw health bar
- [ ] Display player status
- [ ] Update UI when damaged
- [ ] Test health lifecycle

---

## Episode 7 - Starfield

- [ ] Create starfield background (should be static)
- [ ] Add scrolling stars
- [ ] Implement parallax effect

---

## Episode 8 - Animating Stars

- [ ] Add star animations
- [ ] Create twinkling effects
- [ ] Add different star speeds
- [ ] Star depth perception

---

## Episode 9 - Game Over

- [ ] Detect player death
- [ ] Create game-over state
- [ ] Display game-over screen
- [ ] Add restart functionality
- [ ] Reset gameplay state

---

## Episode 10 - More Bullets

- [ ] create object for bullet
- [ ] Create multiple bullet types
- [ ] Refactor projectile management
- [ ] Add projectile effects
- [ ] Improve firing system
- [ ] Optimize projectile updates

---

## Episode 11 - Enemies

- [ ] Create enemy object
- [ ] Spawn enemies
- [ ] Implement enemy movement
- [ ] Draw enemy sprites
- [ ] Remove enemies when destroyed

---

## Episode 12 - Collisions

- [ ] Detect bullet-enemy collisions
- [ ] Detect player-enemy collisions
- [ ] Apply damage correctly
- [ ] Remove destroyed entities
- [ ] Debug collision issues

---

## Episode 13 - Invulnerability

- [ ] Add damage cooldown
- [ ] Implement invulnerability timer
- [ ] Add flashing visual effect
- [ ] Prevent repeated damage
- [ ] Test recovery flow

---

## Episode 14 - Explosions

- [ ] Create explosion object
- [ ] Trigger explosions on enemy death
- [ ] Animate explosion frames
- [ ] Clean up finished explosions
- [ ] Balance visual timing

---

## Episode 15 - Better Explosions

- [ ] Improve explosion visuals
- [ ] Add particles
- [ ] Create size variations
- [ ] Enhance animation timing
- [ ] Reuse particle system

---

## Episode 16 - Shockwaves

- [ ] Create shockwave effect
- [ ] Add expanding-circle animation
- [ ] Trigger on large explosions
- [ ] Tune duration and size
- [ ] Optimize effects

---

## Episode 17 - Music

- [ ] Compose background music
- [ ] Add playback controls
- [ ] Create game-state music handling
- [ ] Loop tracks correctly
- [ ] Verify audio transitions

---

## Episode 18 - More Enemies

- [ ] Add new enemy types
- [ ] Create enemy variants
- [ ] Balance movement speeds
- [ ] Balance health values
- [ ] Test encounter variety

---

## Episode 19 - Big Enemies

- [ ] Create mini-boss enemy
- [ ] Add large sprites
- [ ] Add increased health
- [ ] Create custom movement patterns
- [ ] Balance difficulty

---

## Episode 20 - Enemy Spawns

- [ ] Create spawn manager
- [ ] Implement wave system
- [ ] Add spawn timers
- [ ] Control pacing
- [ ] Test progression

---

## Episode 21 - Enemy Movement

- [ ] Create reusable movement patterns
- [ ] Add directional movement
- [ ] Add sine-wave movement
- [ ] Support pattern selection
- [ ] Test enemy readability

---

## Episode 22 - Enemy Attacks

- [ ] Add enemy attack logic
- [ ] Create attack cooldowns
- [ ] Add firing behavior
- [ ] Balance attack frequency
- [ ] Test difficulty

---

## Episode 23 - Enemy Bullets

- [ ] Create enemy bullet objects
- [ ] Spawn enemy projectiles
- [ ] Detect player hits
- [ ] Remove off-screen bullets
- [ ] Test projectile performance

---

## Episode 24 - Spread Shots

- [ ] Create spread-shot system
- [ ] Fire multiple projectiles
- [ ] Configure firing angles
- [ ] Balance shot density
- [ ] Test weapon effectiveness

---

## Episode 25 - Aimed Shots

- [ ] Calculate direction to player
- [ ] Fire aimed projectiles
- [ ] Create tracking attacks
- [ ] Balance projectile speed
- [ ] Improve enemy accuracy

---

## Episode 26 - Pickups

- [ ] Create collectible items
- [ ] Add health pickups
- [ ] Add weapon pickups
- [ ] Detect item collection
- [ ] Add pickup effects
- [ ] Balance drop rates

---

# Final Milestone Review

By the end of the playlist, you should have:

- [ ] Playable player ship
- [ ] Smooth movement and animation
- [ ] Bullet and weapon systems
- [ ] Health and damage system
- [ ] Starfield background
- [ ] Game-over flow
- [ ] Enemy spawning and movement
- [ ] Collision detection
- [ ] Explosion and shockwave effects
- [ ] Audio and music
- [ ] Multiple enemy types
- [ ] Mini-bosses
- [ ] Enemy bullets and attacks
- [ ] Spread and aimed shots
- [ ] Pickup system

---

# Optional Stretch Goals

- [ ] Boss encounters
- [ ] Score system
- [ ] High-score table
- [ ] Difficulty settings
- [ ] Stage progression
- [ ] Screen shake effects
- [ ] Advanced particle engine
- [ ] Save system
- [ ] Title screen
- [ ] Pause menu
- [ ] Cartridge size optimization


## Episode 27 - Score System

- [ ] Create player score variable
- [ ] Award score for enemy destruction
- [ ] Award bonus score for pickups
- [ ] Create score display UI
- [ ] Format large score values
- [ ] Test score progression

---

## Episode 28 - High Score

- [ ] Create high-score variable
- [ ] Compare current score against best score
- [ ] Display high score on screen
- [ ] Update record when beaten
- [ ] Reset score on new game
- [ ] Test game-over integration

---

## Episode 29 - Game Polish

- [ ] Add screen shake effects
- [ ] Improve explosion feedback
- [ ] Improve pickup feedback
- [ ] Add sound effect polish
- [ ] Adjust enemy balance
- [ ] Tune player movement
- [ ] Remove unused code
- [ ] Perform complete playtest

---

### Milestone Review

By the end of Episode 29:

- [ ] Player movement complete
- [ ] Weapon system complete
- [ ] Enemy system complete
- [ ] Collision system complete
- [ ] Effects system complete
- [ ] Pickup system complete
- [ ] Score system complete
- [ ] High-score tracking complete
- [ ] Core game loop fully playable