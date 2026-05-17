# Voice-Controlled AR Robot — ARKit + RealityKit + Speech Recognition

Control a 3D animated robot in augmented reality using your voice — place it in the real world, then command it to move forward, back, left, or right. The robot plays a walking animation as it moves.

---

## Demo

| Robot Placed in AR | Walking Animation | Direction Control |
|---|---|---|
| ![AR Robot Standing](RobotPlacedinAR.jpeg) | ![Robot Walking](WalkingAnimation.jpeg) | ![Controls](DirectionControl.jpeg) |

> Robot is anchored to a real-world horizontal surface via ARKit raycasting. Voice commands trigger movement and 3D walk animation in real time.

---

## 🧠 What Makes This Interesting

Most AR apps are **passive** — users view or place objects, nothing more.

This app makes AR **interactive**:
- Tap to place a 3D robot on any real-world surface (desk, floor, table)
- Speak a command → robot moves and animates in real time
- Button fallback controls included for environments where speech isn't ideal
- Auto-resets audio session on app background using `ScenePhase`

---

## ⚙️ Tech Stack

| Layer | Technology |
|---|---|
| AR Framework | ARKit, RealityKit |
| 3D Model & Animation | `.reality` / `.usdz` with `availableAnimations` |
| Speech Recognition | `SFSpeechRecognizer`, `AVAudioEngine` |
| UI | UIKit, Storyboard, `UIViewRepresentable` |
| Plane Detection | `ARWorldTrackingConfiguration` — horizontal planes |
| 3D Math | `simd_float3`, `simd_quatf`, `GLKMathDegreesToRadians` |

---

## 🎙️ Voice Commands

| Command | Action |
|---|---|
| `"forward"` | Robot moves forward + plays walk animation |
| `"back"` | Robot moves backward + plays walk animation |
| `"left"` | Robot rotates 90° left |
| `"right"` | Robot rotates 90° right |

Speech recognition runs continuously via `SFSpeechAudioBufferRecognitionRequest` — no button press needed.

---

## 🏗️ Architecture & Key Implementation Details

**Plane Detection & Raycasting**
```swift
let raycastResult = arView.raycast(from: tapLocation, allowing: .estimatedPlane, alignment: .horizontal)
let worldPos = simd_make_float3(firstResult.worldTransform.columns.3)
```
Tap converts 2D screen point → 3D world coordinate via ARKit raycasting. Robot is anchored at that exact real-world position.

**Voice → Movement Pipeline**
```swift
// Audio captured → passed to speech recognizer → last word extracted → move()
let recognizedText = result.bestTranscription.segments.last
self.move(direction: recognizedText?.substring.lowercased() ?? "forward")
```

**3D Movement with simd**
```swift
// Forward movement in robot's local space
moveToLocation.translation = (robotEntity?.transform.translation)! + simd_float3(x: 0, y: 0, z: 30)
robotEntity?.move(to: moveToLocation, relativeTo: robotEntity, duration: movementDuration)
```

**Walk Animation Sync**
```swift
// Animation plays exactly as long as movement duration
robotEntity?.playAnimation(walkAnimation.repeat(duration: movementDuration), transitionDuration: 0.5)
```

**Rotation via Quaternion**
```swift
let rotateAngle = simd_quatf(angle: GLKMathDegreesToRadians(90), axis: SIMD3(x: 0, y: 1, z: 0))
robotEntity?.setOrientation(rotateAngle, relativeTo: robotEntity)
```

---

## 🚀 How to Run

1. Clone the repo
2. Open `VoiceControlWithRealityKitUIKit.xcodeproj` in Xcode
3. Connect a **physical iPhone** (ARKit does not run on Simulator)
4. Select your development team in Signing & Capabilities
5. Build & Run — tap any flat surface to place the robot, then speak

**Requirements:**
- iOS 15+
- Xcode 14+
- Physical device with A9 chip or later
- Microphone + Camera permissions (prompted on first launch)

---

## 📂 Project Structure

```
VoiceControlWithRealityKitUIKit/
├── ViewController.swift       # Core AR + Speech logic
├── Main.storyboard            # ARView + button layout
├── robot.usdz                 # 3D robot model with walk animation
└── Info.plist                 # Camera + Microphone usage descriptions
```

---

## 🔮 Possible Extensions

- Add more voice commands (`"spin"`, `"jump"`, `"stop"`)
- Multi-robot placement and control
- Core ML gesture recognition to replace voice commands
- Haptic feedback on movement confirmation

---

## 👨‍💻 Author

**Hiren Mistry** — iOS Developer  
[GitHub](https://github.com/Hiren125) · [LinkedIn](https://www.linkedin.com/in/hm108/)
