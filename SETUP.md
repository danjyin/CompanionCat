# CompanionCat — Setup Guide

## Prerequisites
- Mac with Xcode 15.3+
- Apple Developer account (free works for simulator; paid for device + App Store)
- iOS 17+ target

---

## Opening the project

1. Copy the entire `CompanionCat/` folder to your Mac.
2. Open `CompanionCat.xcodeproj` in Xcode.
3. In the **Signing & Capabilities** tab for each target, set your Team and update the bundle IDs:
   - Main app: `com.yourcompany.companioncat`
   - Widget: `com.yourcompany.companioncat.widget`
   - Live Activity: `com.yourcompany.companioncat.liveactivity`

---

## App Group (required for widgets)

1. In Xcode, select the **CompanionCat** target → Signing & Capabilities → + Capability → **App Groups**.
2. Add group ID: `group.com.yourcompany.companioncat`
3. Repeat for **CompanionCatWidget** and **CompanionCatLiveActivity** targets.
4. Update `WidgetSyncService.swift` and `CompanionCatWidget.swift` with your actual group ID.

---

## AI Configuration (optional for MVP)

The app ships with a **mock AI** mode that returns curated cat responses without any API call. This is perfect for testing.

To use a real LLM:
1. Go to **Settings** tab in the app.
2. Set **AI Provider** to Anthropic Claude or OpenAI GPT.
3. Enter your API key.
4. The key is stored locally in `UserDefaults` on-device only.

Alternatively, hardcode in `CompanionCatApp.swift`:
```swift
CompanionAIService.shared.configure(with: .anthropic(apiKey: "sk-ant-..."))
```

---

## Live Activities

Requires a **real device** (not simulator) running iOS 16.2+.
The `CatLiveActivityManager` class handles start/update/end.
Call `CatLiveActivityManager.shared.start(...)` from `CareViewModel` or `HomeViewModel` on meaningful care events.

---

## Folder structure

```
CompanionCat/
  App/           — Entry point, AppRouter
  Models/        — SwiftData models
  Services/      — Business logic, AI, persistence
  ViewModels/    — MVVM ViewModels
  Features/      — Screen views (Home, Chat, Care, Memory, Settings)
  UI/            — Theme, animations, reusable components
  Resources/     — Mock data

CompanionCatWidget/        — WidgetKit extension
CompanionCatLiveActivity/  — ActivityKit Live Activity
```

---

## Phase completion status

| Phase | Status |
|-------|--------|
| 0 — Scaffolding & architecture | ✅ Complete |
| 1 — Data models & persistence | ✅ Complete |
| 2 — PetSimulationEngine | ✅ Complete |
| 3 — Home & Care screens | ✅ Complete |
| 4 — Chat & memory | ✅ Complete |
| 5 — AI abstraction & prompt builder | ✅ Complete |
| 6 — WidgetKit extension | ✅ Complete |
| 7 — Live Activity | ✅ Complete |
| 8 — Settings & privacy | ✅ Complete |
| 9 — Onboarding | TODO |
| 10 — Asset replacement (real cat art) | TODO |
| 11 — App Store assets & metadata | TODO |

---

## Next steps

### Real cat art
Replace `CatAnimationView.swift` with:
- A **Rive** animation (`.riv` file) using `RiveRuntime` SPM package, or
- A **SpriteKit** sprite sheet, or
- A real SwiftUI illustration with more detailed shapes.

### Onboarding
Add an `OnboardingView` shown once on first launch:
- Ask for cat name
- Ask for user name
- Explain memory and privacy
- Request notification permission

### Supabase / cloud sync (post-MVP)
- Add `supabase-swift` SPM package
- Create anonymous session on first launch
- Sync `PetState` and `MemoryItem` to Supabase for cross-device support

### Voice input (post-MVP)
- Add `AVFoundation` + `Speech` framework
- Add microphone permission to Info.plist
- Wire into `ChatView` as an alternate input mode
