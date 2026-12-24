# 🧩✨ BlockNova — Cosmic Block Puzzle Adventure!

**BlockNova** is a vibrant, cosmic-themed block puzzle game built with Flutter. Drag, drop, and blast blocks across a glowing board, build combos, unlock levels, and chase the highest score in a fun, polished arcade experience. 🌌🚀

With chunky toon visuals, satisfying effects, boosters, and a level progression system, **BlockNova** turns classic block-puzzle gameplay into a colorful space adventure.

---

## ✨ About BlockNova

**BlockNova** is a modern **Flutter puzzle game** designed with a playful cosmic UI, smooth animations, and satisfying gameplay feedback.

It combines relaxing puzzle mechanics with progression and challenge through:

🌌 Cosmic / Toon Visual Style  
🧩 Classic Drag-and-Drop Block Puzzle Gameplay  
⭐ Level Mode with Stars, Timer, and Progression  
💥 Combos, Line Clears, and Score Chasing  
🛠️ Boosters for Smart Comebacks  
🔊 Sound, Music, and Haptic Feedback

Everything is crafted to feel **fun, responsive, colorful, and easy to pick up**. 💖

---

## 🚀 Key Features

### 🧩 Classic Block Puzzle Gameplay

- Place block shapes on a **6x6 board** by dragging them from the dock.
- Fill complete **rows** or **columns** to clear them and earn points.
- Plan your moves carefully — when no available piece can fit, the run ends.
- Smooth drag preview / ghost placement for accurate drops.

---

### ⭐ Level Mode & Progression

- Play through a **15-level progression map** with a colorful level selection screen.
- Each level includes a **countdown timer** and a **3-star score system**.
- Reach **3 stars** to complete the level instantly.
- When the timer ends:
  - **1 / 2 / 3 stars** → level passed, next level unlocked.
  - **0 stars** → retry the level.
- Progress, unlocked levels, and best stars are saved locally.

---

### 💥 Combos, Score & Effects

- Earn points for placing blocks and clearing lines.
- Build **combos** by clearing lines on consecutive moves.
- Animated pop, clear, burst, shake, and floating score effects make every move feel rewarding.
- Track your current score and best score.

---

### 🛠️ Boosters & Power-Ups

- **Undo** ↩️ — revert your last move.
- **Shuffle** 🔀 — refresh available shapes.
- **Hammer** 🔨 — remove a single block.
- **Bomb** 💣 — clear a 3x3 area.
- Booster counts are saved and managed during gameplay.

---

### 🎮 Game Screens & Experience

- **Splash / Home** flow with a polished cosmic interface.
- **Level Selection Map** showing unlocked levels, stars, and progress.
- **Game Screen** with HUD, timer/stars (level mode), booster bar, and piece dock.
- **Pause Dialog** with Resume / Restart / Home actions.
- **Game Over / Level Result** overlays for retrying or moving forward.
- **Tutorial / Coach Marks** to help new players learn the basics.

---

### ⚙️ Settings & Persistence

- Toggle **Sound**, **Music**, and **Vibration**.
- Local save data with `shared_preferences`:
  - best score
  - total games / blocks placed / lines cleared
  - booster counts
  - unlocked level
  - stars per level

---

## 🛠 Tech & Architecture

BlockNova is built using **modern Flutter & Dart practices** for smooth gameplay and a responsive UI.

### 🧠 Tech Stack

| Layer | Details |
|------|---------|
| Framework 🎨 | Flutter (Dart SDK `^3.13.4`) |
| State / App Flow 🧠 | `provider` |
| Local Storage 💾 | `shared_preferences` |
| Audio 🔊 | `audioplayers` |
| UI Style 🌌 | Custom toon/cosmic widgets, animations, painters |
| Platform 📱 | Android / iOS / Windows / Web / Linux / macOS (Flutter) |

---

### ⚙️ App Qualities

- ✅ **Fun & Addictive Block Puzzle Loop** 🧩
- ✅ **Level Progression with Stars + Timer** ⭐
- ✅ **Smooth Animations & Visual Feedback** ✨
- ✅ **Offline Local Progress Saving** 📴
- ✅ **Boosters for Strategic Play** 🛠️
- ✅ **Responsive Cosmic UI** 🌌

---

## 📸 Screenshots

### 🏠 Splash & Game Mood

| 🌌 Splash | 🎮 Game Mood |
|----------|--------------|
| ![Splash](assets/readmeassets/splash.jpg) | ![Mood](assets/readmeassets/mood.jpg) |

---

### 🧩 Gameplay & Levels

| 🕹️ Game Screen | ⭐ Level Map |
|---------------|-------------|
| ![Game Screen](assets/readmeassets/gamescreen.jpg) | ![Level Map](assets/readmeassets/gamelevel.jpg) |

---

## 🛠 Installation & Setup

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/your-username/BlockMagic.git
cd BlockMagic
```

### 2️⃣ Install Dependencies

```bash
flutter pub get
```

### 3️⃣ Run the Application

```bash
flutter run
```

---

## 📁 Project Structure (Main)

```text
lib/
  core/        # constants, services, utilities, shared widgets
  features/
    splash/    # splash screen
    home/      # home screen
    levels/    # level selection/map
    game/      # gameplay logic, screens, widgets
    settings/  # settings screen
```

---

## 📄 Credits

Designed & developed as a fun cosmic block puzzle experience with Flutter.  
**BlockNova** — place blocks, clear lines, chase combos, and master every level. 🧩🌟
