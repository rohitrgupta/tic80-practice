# Pico-8 Advanced Shmup (Lazy Devs) - Task Checklist

> Goal: Build a feature-rich scrolling shmup while learning reusable game architecture, effects systems, enemies, and advanced Pico-8 techniques. Based on the playlist structure visible in the Advanced Shmup series. 【1-3b2510】

---

## Episode 1 - Project Foundation
- [ ] Create new Advanced Shmup cartridge
- [ ] Set up project structure
- [ ] Define core game loop
- [ ] Create player entity skeleton
- [ ] Define utility/helper modules
- [ ] Establish coding conventions

## Episode 2 - Engine Architecture
- [ ] Separate update and draw responsibilities
- [ ] Introduce entity management
- [ ] Create object lifecycle process
- [ ] Add debugging helpers
- [ ] Refactor for scalability

## Episode 3 - Rendering Framework
- [ ] Build rendering pipeline
- [ ] Create camera abstraction
- [ ] Define draw order system
- [ ] Test scrolling support
- [ ] Validate sprite rendering

---

## Episode 4 - Modular Scrolling
- [ ] Create scrolling background system
- [ ] Support multiple scrolling layers
- [ ] Decouple scrolling logic
- [ ] Add configurable speeds
- [ ] Verify parallax effect

## Episode 5 - Movement
- [ ] Create movement controller
- [ ] Add acceleration/deceleration
- [ ] Add movement constraints
- [ ] Tune responsiveness
- [ ] Test all movement states

## Episode 6 - Smooth Movement
- [ ] Implement sub-pixel movement
- [ ] Improve motion interpolation
- [ ] Remove movement jitter
- [ ] Verify smooth scrolling
- [ ] Compare before/after behavior

## Episode 7 - Banking
- [ ] Add ship banking visuals
- [ ] Create left/right bank states
- [ ] Interpolate rotation transitions
- [ ] Link banking to movement
- [ ] Fine-tune animation timing

---

## Episode 8 - Shooting
- [ ] Build projectile system
- [ ] Create firing controls
- [ ] Add cooldown management
- [ ] Create bullet update logic
- [ ] Remove offscreen projectiles

## Episode 9 - Better Shooting
- [ ] Refactor firing system
- [ ] Add weapon configuration
- [ ] Improve firing effects
- [ ] Prepare for upgrades
- [ ] Test upgrade compatibility

## Episode 10 - Explosions
- [ ] Create explosion entity
- [ ] Add enemy death effects
- [ ] Animate explosions
- [ ] Add cleanup logic
- [ ] Optimize particle count

---

## Episode 11 - Dithering
- [ ] Learn Pico-8 dithering techniques
- [ ] Create transparency illusion
- [ ] Apply to visual effects
- [ ] Add depth variations
- [ ] Test performance impact

## Episode 12 - Blob Grapes
- [ ] Build blob particle effect
- [ ] Group particles into clusters
- [ ] Add procedural variation
- [ ] Test enemy death integration

## Episode 13 - Blob Animation
- [ ] Animate particle clusters
- [ ] Add frame transitions
- [ ] Improve procedural feel
- [ ] Add timing controls

## Episode 14 - Blob Color
- [ ] Add color variation system
- [ ] Improve visual readability
- [ ] Create effect palettes
- [ ] Apply color transitions

## Episode 15 - Sparks
- [ ] Create spark effect generator
- [ ] Spawn impact particles
- [ ] Add velocity and decay
- [ ] Reuse effect framework

---

## Episode 16 - Side-Scrolling
- [ ] Add horizontal scrolling support
- [ ] Extend camera movement
- [ ] Handle map transitions
- [ ] Create side-scroll prototype
- [ ] Verify compatibility with systems

## Episode 17 - Tilemap Design
- [ ] Design playfield layout
- [ ] Create terrain tiles
- [ ] Build tilemap workflow
- [ ] Add map organization strategy
- [ ] Document tile usage

## Episode 18 - First Prototype
- [ ] Assemble major game systems
- [ ] Run gameplay test
- [ ] Find missing features
- [ ] Document improvements
- [ ] Create prototype milestone build

---

## Episode 19 - State Machine
- [ ] Create state machine framework
- [ ] Add state transitions
- [ ] Create game states
- [ ] Add pause/state handling
- [ ] Remove hardcoded state logic

## Episode 20 - Sprite System
- [ ] Build reusable sprite manager
- [ ] Centralize sprite handling
- [ ] Add sprite properties
- [ ] Improve animation workflow
- [ ] Reduce duplicated code

## Episode 21 - Symmetry
- [ ] Create symmetry tools
- [ ] Generate mirrored sprites
- [ ] Apply to enemy design
- [ ] Improve asset production speed

## Episode 22 - Split 2D
- [ ] Implement pseudo-3D techniques
- [ ] Separate depth layers
- [ ] Create perspective illusion
- [ ] Test rendering order

---

## Episode 23 - Enemies
- [ ] Create enemy architecture
- [ ] Build enemy update loop
- [ ] Add movement behavior
- [ ] Spawn enemy instances
- [ ] Test enemy lifecycle

## Episode 24 - Bullets
- [ ] Refactor bullet handling
- [ ] Support multiple bullet types
- [ ] Add enemy bullets
- [ ] Improve projectile performance

## Episode 25 - Collisions
- [ ] Create collision system
- [ ] Detect bullet-enemy hits
- [ ] Detect player damage
- [ ] Add collision responses
- [ ] Profile performance

---

# End-of-Module Review

After Episode 25:

- [ ] Player movement is polished
- [ ] Banking system works
- [ ] Modular scrolling implemented
- [ ] Shooting system supports upgrades
- [ ] Explosions and particle effects completed
- [ ] Tilemap scrolling is functional
- [ ] State machine architecture established
- [ ] Enemy framework operational
- [ ] Collision system stable
- [ ] Prototype build playable

# Recommended Stretch Goals

- [ ] Boss framework
- [ ] Weapon upgrade system
- [ ] Game save data
- [ ] Stage scripting
- [ ] Dynamic difficulty
- [ ] Screen shake manager
- [ ] Advanced particle engine
- [ ] Score multiplier system
- [ ] Replay system
- [ ] Cartridge size optimization

## Episode 26 - Gameplay Integration
- [ ] Integrate existing systems into a complete gameplay loop
- [ ] Remove prototype-only code
- [ ] Refactor entity updates
- [ ] Improve debugging workflow
- [ ] Verify all systems work together

## Episode 27 - Architecture Refinement
- [ ] Reduce code duplication
- [ ] Separate data from behavior
- [ ] Improve object lifecycle management
- [ ] Review performance bottlenecks
- [ ] Clean project structure

## Episode 28 - System Consolidation
- [ ] Standardize entity creation
- [ ] Create reusable helper APIs
- [ ] Improve update ordering
- [ ] Document subsystem dependencies
- [ ] Prepare for data-driven content

## Episode 29 - Content Expansion
- [ ] Add more gameplay scenarios
- [ ] Test enemy variety
- [ ] Improve balancing systems
- [ ] Create additional test cases
- [ ] Establish content workflow

## Episode 30 - Editor Preparation
- [ ] Prepare structures for external content editing
- [ ] Separate game data from engine logic
- [ ] Define editor requirements
- [ ] Create serialization plan
- [ ] Review architecture scalability

---

## Episode 31 - Adding Data
- [ ] Design data storage format
- [ ] Create data definitions
- [ ] Create loading pipeline
- [ ] Add validation checks
- [ ] Test runtime data updates

## Episode 32 - Sprite Editor
- [ ] Build custom sprite editing tools
- [ ] Support sprite selection
- [ ] Support sprite modification
- [ ] Store sprite metadata
- [ ] Save and reload sprite edits

## Episode 33 - Sprite UI
- [ ] Create sprite editor interface
- [ ] Add visual feedback
- [ ] Create tool panels
- [ ] Improve workflow efficiency
- [ ] Test usability

## Episode 34 - Robustness
- [ ] Handle invalid inputs
- [ ] Improve error handling
- [ ] Add defensive checks
- [ ] Protect editor state
- [ ] Verify data integrity

## Episode 35 - The Wall
- [ ] Implement wall/obstacle entities
- [ ] Add collision geometry
- [ ] Render environmental hazards
- [ ] Test movement restrictions
- [ ] Balance obstacle placement

---

## Episode 36 - Animation System
- [ ] Create reusable animation framework
- [ ] Define animation states
- [ ] Support animation transitions
- [ ] Add frame timing controls
- [ ] Integrate animations with entities

## Episode 37 - Enemy Database
- [ ] Create centralized enemy definitions
- [ ] Store enemy statistics
- [ ] Store behaviors separately
- [ ] Enable easy enemy creation
- [ ] Verify database-driven spawning

## Episode 38 - Collision System
- [ ] Refactor collision handling
- [ ] Create generic collision API
- [ ] Support multiple collision types
- [ ] Improve collision performance
- [ ] Add debugging visualization

## Episode 39 - Hitbox Editor
- [ ] Create hitbox editing tool
- [ ] Display hitboxes visually
- [ ] Edit hitbox dimensions
- [ ] Save hitbox configurations
- [ ] Validate accuracy in gameplay

## Episode 40 - Death
- [ ] Add player death sequence
- [ ] Create death animations
- [ ] Handle cleanup correctly
- [ ] Add respawn/game-over logic
- [ ] Verify state transitions

---

## Episode 41 - Spawn Schedule
- [ ] Create enemy spawn scheduler
- [ ] Add timed spawning
- [ ] Define encounter sequences
- [ ] Test pacing
- [ ] Create basic level scripting

## Episode 42 - Schedule Editor
- [ ] Build spawn editing interface
- [ ] Create timeline controls
- [ ] Add spawn insertion/removal
- [ ] Save schedules
- [ ] Validate generated encounters

## Episode 43 - Schedule Preview
- [ ] Create schedule playback mode
- [ ] Preview enemy waves
- [ ] Visualize spawn timing
- [ ] Debug scheduling issues
- [ ] Improve balancing workflow

## Episode 44 - Timeline
- [ ] Create timeline framework
- [ ] Support event sequencing
- [ ] Add timeline markers
- [ ] Create time navigation controls
- [ ] Integrate with spawn system

## Episode 45 - Mouse UI
- [ ] Add mouse input support
- [ ] Create clickable widgets
- [ ] Add mouse hover states
- [ ] Improve editor usability
- [ ] Test input edge cases

---

## Episode 46 - Clicking Enemies
- [ ] Select enemies with mouse
- [ ] Highlight selected objects
- [ ] Display enemy properties
- [ ] Modify enemy data visually
- [ ] Improve editor feedback

## Episode 47 - Dropdown
- [ ] Create dropdown UI component
- [ ] Support option selection
- [ ] Reuse component across editor
- [ ] Improve navigation workflow
- [ ] Test UI interactions

## Episode 48 - Enemy Behavior
- [ ] Define behavior framework
- [ ] Separate movement from entities
- [ ] Add configurable actions
- [ ] Support reusable AI patterns
- [ ] Build behavior library

## Episode 49 - Making Brains
- [ ] Create enemy AI architecture
- [ ] Design brain system
- [ ] Define decision flow
- [ ] Connect brains to enemies
- [ ] Test modular behaviors

## Episode 50 - Brain Editor
- [ ] Create enemy AI editor
- [ ] Edit behaviors visually
- [ ] Save brain definitions
- [ ] Preview AI execution
- [ ] Validate editor-generated behaviors

---
# Milestone Review (Episodes 26-50)

By the end of Episode 50 you should have:

- [ ] Data-driven architecture
- [ ] Sprite editing tools
- [ ] Hitbox editor
- [ ] Animation system
- [ ] Enemy database
- [ ] Generic collision framework
- [ ] Spawn scheduling system
- [ ] Timeline editor
- [ ] Mouse-driven editor UI
- [ ] Data-driven enemy AI ("Brains")
- [ ] Fully reusable content-authoring pipeline

---

## Episode 51 - Brain Preview

- [ ] Create AI preview mode
- [ ] Simulate enemy behavior without gameplay
- [ ] Visualize AI state transitions
- [ ] Display active commands
- [ ] Debug incorrect behavior logic
- [ ] Verify reusable brain definitions

---

## Episode 52 - Brain Metadata

- [ ] Add metadata to brain definitions
- [ ] Create names and categories
- [ ] Store descriptions
- [ ] Add searchable tags
- [ ] Improve editor organization
- [ ] Validate brain loading process

---

## Episode 53 - Simple Attacks

- [ ] Create first scripted attack patterns
- [ ] Add attack timing controls
- [ ] Separate attacks from movement
- [ ] Support attack configuration
- [ ] Test attacks across enemy types
- [ ] Build reusable attack templates

---

## Episode 54 - Brain Goto

- [ ] Implement AI jumps/transitions
- [ ] Add behavior loops
- [ ] Create branching logic
- [ ] Support conditional execution
- [ ] Improve flexibility of AI scripts
- [ ] Test state transitions

---

## Episode 55 - Enemy Turnaround

- [ ] Add direction reversal behavior
- [ ] Create turning animations
- [ ] Support mid-route changes
- [ ] Integrate with brain system
- [ ] Verify edge cases
- [ ] Reuse turnaround commands

---

## Episode 56 - Advanced Movement

- [ ] Add movement commands to brains
- [ ] Support velocity changes
- [ ] Add acceleration handling
- [ ] Create reusable movement patterns
- [ ] Test chained actions

---

## Episode 57 - Waypoints

- [ ] Create waypoint system
- [ ] Add path definitions
- [ ] Enable enemy navigation
- [ ] Visualize waypoints
- [ ] Support reusable patrol routes

---

## Episode 58 - Path Editor

- [ ] Create waypoint editing tools
- [ ] Add drag-and-drop editing
- [ ] Store path definitions
- [ ] Preview movement paths
- [ ] Validate path execution

---

## Episode 59 - Curved Movement

- [ ] Add spline-based paths
- [ ] Create smooth movement arcs
- [ ] Support configurable curvature
- [ ] Integrate with waypoint system
- [ ] Test gameplay readability

---

## Episode 60 - Attack Sequencing

- [ ] Chain multiple attack phases
- [ ] Create attack timeline
- [ ] Add delays and cooldowns
- [ ] Support pattern transitions
- [ ] Test complex encounters

---

## Episode 61 - Projectile Patterns

- [ ] Create reusable projectile definitions
- [ ] Support configurable spreads
- [ ] Add pattern parameters
- [ ] Separate projectile logic
- [ ] Test various firing styles

---

## Episode 62 - Pattern Editor

- [ ] Build projectile-pattern editor
- [ ] Add real-time preview
- [ ] Save pattern templates
- [ ] Create export format
- [ ] Enable rapid iteration

---

## Episode 63 - Radial Attacks

- [ ] Create circular firing patterns
- [ ] Add burst attacks
- [ ] Support configurable angles
- [ ] Tune difficulty levels
- [ ] Test boss-style attacks

---

## Episode 64 - Rotating Patterns

- [ ] Add rotating bullet systems
- [ ] Create spinning attack behaviors
- [ ] Support speed controls
- [ ] Make patterns reusable
- [ ] Verify performance

---

## Episode 65 - Multi-Phase Enemies

- [ ] Introduce behavior phases
- [ ] Trigger phase transitions
- [ ] Support HP-based changes
- [ ] Add difficulty escalation
- [ ] Connect phases to brains

---

## Episode 66 - Enemy Groups

- [ ] Create coordinated enemy waves
- [ ] Synchronize spawns
- [ ] Support shared commands
- [ ] Add wave-level behaviors
- [ ] Test encounter balance

---

## Episode 67 - Formation System

- [ ] Build formation framework
- [ ] Add formation types
- [ ] Maintain enemy alignment
- [ ] Support dynamic movement
- [ ] Test formation reuse

---

## Episode 68 - Mini Bosses

- [ ] Create mini-boss architecture
- [ ] Add increased durability
- [ ] Create attack stages
- [ ] Add unique visuals
- [ ] Test progression pacing

---

## Episode 69 - Boss Framework

- [ ] Create dedicated boss entity
- [ ] Build boss state machine
- [ ] Support multiple phases
- [ ] Add attack scheduling
- [ ] Design reusable boss framework

---

## Episode 70 - Boss Interface

- [ ] Create boss health display
- [ ] Add phase indicators
- [ ] Display warning messages
- [ ] Improve encounter feedback
- [ ] Test readability

---

## Episode 71 - Boss Patterns

- [ ] Design boss attack patterns
- [ ] Create pattern sequencing
- [ ] Add cooldown management
- [ ] Support pattern transitions
- [ ] Test difficulty progression

---

## Episode 72 - Checkpoints

- [ ] Create checkpoint system
- [ ] Save stage progress
- [ ] Restore player state
- [ ] Handle reload logic
- [ ] Test edge cases

---

## Episode 73 - Wave Management

- [ ] Refine wave progression
- [ ] Add wave completion conditions
- [ ] Track encounter states
- [ ] Improve stage pacing
- [ ] Balance difficulty curve

---

## Episode 74 - Stage Events

- [ ] Create stage event framework
- [ ] Trigger scripted moments
- [ ] Add timeline integration
- [ ] Support environmental events
- [ ] Test event sequencing

---

## Episode 75 - Level Authoring

- [ ] Complete level-authoring workflow
- [ ] Integrate all content tools
- [ ] Build a full stage
- [ ] Populate enemy schedules
- [ ] Configure boss encounters
- [ ] Perform full playtest
- [ ] Fix balance issues

---

# Milestone Review (Episodes 51-75)

By this stage you should have:

- [ ] Fully data-driven enemy AI
- [ ] Attack scripting system
- [ ] Projectile pattern editor
- [ ] Path and waypoint editor
- [ ] Formation system
- [ ] Wave scheduler
- [ ] Mini-boss infrastructure
- [ ] Boss framework
- [ ] Stage event system
- [ ] Checkpoint support
- [ ] Complete level-authoring workflow

## Episode 76 - Stage Completion

- [ ] Finish primary stage layout
- [ ] Verify wave progression
- [ ] Balance enemy density
- [ ] Test pacing throughout stage
- [ ] Remove dead content

---

## Episode 77 - Advanced Enemy Behaviors

- [ ] Add complex behavior chains
- [ ] Combine movement and attacks
- [ ] Create reusable AI modules
- [ ] Validate behavior editor output
- [ ] Improve enemy variety

---

## Episode 78 - Elite Enemies

- [ ] Create elite enemy archetypes
- [ ] Add improved health values
- [ ] Add unique attack patterns
- [ ] Introduce encounter mechanics
- [ ] Playtest difficulty

---

## Episode 79 - Mid-Boss Design

- [ ] Build mid-boss encounter
- [ ] Add multiple attack phases
- [ ] Create visual telegraphs
- [ ] Test fairness
- [ ] Tune HP and timing

---

## Episode 80 - Boss Intro System

- [ ] Create warning sequence
- [ ] Add transition events
- [ ] Trigger boss entrance
- [ ] Add camera effects
- [ ] Test encounter startup

---

## Episode 81 - Boss Phase System

- [ ] Create boss state machine
- [ ] Add HP thresholds
- [ ] Implement phase changes
- [ ] Add phase-specific attacks
- [ ] Validate transitions

---

## Episode 82 - Boss Bullet Patterns

- [ ] Create radial attacks
- [ ] Create aimed attacks
- [ ] Create spread attacks
- [ ] Combine patterns
- [ ] Balance survivability

---

## Episode 83 - Boss Polish

- [ ] Add special effects
- [ ] Improve readability
- [ ] Add damage feedback
- [ ] Improve death sequence
- [ ] Add visual impact

---

## Episode 84 - Stage Clear

- [ ] Create win condition
- [ ] Add stage completion screen
- [ ] Track statistics
- [ ] Handle progression state
- [ ] Verify restart path

---

## Episode 85 - Score System

- [ ] Create scoring framework
- [ ] Award enemy score values
- [ ] Add score display
- [ ] Track best scores
- [ ] Verify calculations

---

## Episode 86 - Combo System

- [ ] Create combo mechanics
- [ ] Build combo timer
- [ ] Reward aggressive play
- [ ] Display combo information
- [ ] Balance scoring

---

## Episode 87 - Pickups & Rewards

- [ ] Add collectible drops
- [ ] Add health rewards
- [ ] Add weapon rewards
- [ ] Create pickup effects
- [ ] Balance frequencies

---

## Episode 88 - Weapon Progression

- [ ] Expand player weapons
- [ ] Add upgrade paths
- [ ] Support multiple fire modes
- [ ] Add visual distinctions
- [ ] Tune balance

---

## Episode 89 - HUD Improvements

- [ ] Refine UI layout
- [ ] Add score display
- [ ] Add weapon indicators
- [ ] Add pickup indicators
- [ ] Improve readability

---

## Episode 90 - Sound Effects

- [ ] Add shooting sounds
- [ ] Add explosion sounds
- [ ] Add UI sounds
- [ ] Add boss sounds
- [ ] Normalize volume levels

---

## Episode 91 - Music Integration

- [ ] Create stage music
- [ ] Add boss music
- [ ] Handle transitions
- [ ] Add looping support
- [ ] Test audio flow

---

## Episode 92 - Difficulty Balancing

- [ ] Measure completion rate
- [ ] Tune enemy health
- [ ] Tune projectile speeds
- [ ] Reduce unfair situations
- [ ] Verify challenge level

---

## Episode 93 - Performance Pass

- [ ] Measure CPU usage
- [ ] Profile update loops
- [ ] Reduce allocations
- [ ] Optimize rendering
- [ ] Optimize particles

---

## Episode 94 - Memory Optimization

- [ ] Reduce cartridge size
- [ ] Reuse existing assets
- [ ] Remove unused code
- [ ] Compress data structures
- [ ] Verify memory budget

---

## Episode 95 - Code Cleanup

- [ ] Refactor large modules
- [ ] Remove temporary code
- [ ] Improve naming consistency
- [ ] Add documentation comments
- [ ] Final architecture review

---

## Episode 96 - QA Testing

- [ ] Complete full playthrough
- [ ] Test failure states
- [ ] Test edge cases
- [ ] Verify checkpoints
- [ ] Log remaining bugs

---

## Episode 97 - Release Candidate

- [ ] Fix remaining issues
- [ ] Freeze features
- [ ] Final balance pass
- [ ] Verify exports
- [ ] Build release version

---

## Episode 98 - Ship It

- [ ] Final playtest
- [ ] Publish cartridge
- [ ] Create release notes
- [ ] Capture screenshots
- [ ] Create gameplay GIFs
- [ ] Archive source code
- [ ] Celebrate 🎉

---

# Final Project Review

At completion you should have:

- [ ] Custom game engine
- [ ] Data-driven enemy system
- [ ] Brain editor
- [ ] Spawn editor
- [ ] Timeline editor
- [ ] Projectile system
- [ ] Boss framework
- [ ] Weapon progression
- [ ] Score system
- [ ] Audio system
- [ ] Optimized Pico-8 cartridge
- [ ] Fully playable shmup