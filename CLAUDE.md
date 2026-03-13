# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Wave Walker is a T-Rex runner clone built with LÖVE2D (Love2D), a Lua game framework. The entire game lives in `main.lua`.

## Running the Game

```bash
love .
```

Requires LÖVE2D (`love`) to be installed on the system.

## Architecture

Single-file game (`main.lua`) using LÖVE2D's callback structure:

- `love.load()` — window setup, calls `init()`
- `love.update(dt)` — physics, obstacle spawning, collision detection, scoring
- `love.draw()` — renders ground, player, obstacles, score, game-over screen
- `love.keypressed(key)` — handles jump (space/up) and restart (r/space)
- `init()` — resets all game state (player, obstacles, speed, score)

Game mechanics: player jumps over randomly spawned obstacles that scroll left with increasing speed. Collision uses AABB. Ground is at y=500, gravity is 1800, jump velocity is -750.
