# Foundation Extension Guide

> Scope: how to derive a companion app from `packages/foundation` without
> changing foundation source. The base product is a reference implementation,
> not a store product: billing, compliance and content operations belong to the
> derived app.

## 1. Delivery shape

```
flutter_project/
  packages/foundation/   # reusable: domain + ports + storage + adapters
  lib/                   # reference app (fully replaceable)
  example/               # second app: teacher persona derivation
  docs/                  # this guide
```

Derived apps depend on the foundation package by path:

```yaml
dependencies:
  foundation:
    path: ../packages/foundation
```

Single import entry:

```dart
import 'package:foundation/foundation.dart';
```

## 2. Eight capabilities to ports

| Capability | Port(s) |
|---|---|
| C1 voice interaction | `VoiceInteractionPort`, `AudioInputPort`, `AudioOutputPort`, `ReplyGeneratorPort` |
| C2 timbre | `TimbrePort` |
| C3 memory | `MemoryPort` |
| C4 character | `CharacterPort` |
| C5 tone | `TonePort` |
| C6 habits | `HabitPort` |
| C7 / C8 unlock | `UnlockPolicyPort` |
| Replaceable flow | `InteractionStrategy` |
| Bundle | `FoundationAdapters` |

All state is exposed as `AsyncValue<T>` through Riverpod; the reference app's
`adapterBundleProvider` is overridable through `ProviderScope`.

## 3. Deriving a persona

A persona is **configuration**, not new core code:

1. Pick a `PersonaType` (`lover`, `caregiver`, `teacher`, `friend`, `custom`).
2. Build a `CharacterCard` with the six elements (name, personality, toneRef,
   backstory, relationshipSetting, goals, taboos).
3. Add optional `extendedFields` for app-specific data.
4. Configure `HabitProfile` (catchphrases + user preferences).
5. Choose an `InteractionStrategy` that builds `DialogueRequest` for your flow.
6. Implement `FoundationAdapters` (delegate to `LocalAdapters`, replace only the
   ports you need) and inject it via `ProviderScope.overrideWith`.

### Persona examples

| Persona | Preset direction | Strategy / habits |
|---|---|---|
| Lover | intimate tone, emotional responses | companion strategy + catchphrases |
| Caregiver | caring reminders and routines | task strategy + reminder habits |
| Teacher | explanation, questions, encouragement | teaching strategy (`example/`) |
| Friend | equal-footing chats, empathic listening | companion strategy + preferences |

Concrete content, boundaries and moderation are the derived app's responsibility.
See `example/lib/teacher_persona.dart` and
`example/lib/teacher_interaction_strategy.dart` for a complete working case.

## 4. Replacing the UI

The L4 reference-app screens are a sample. Replace them freely (own theme,
brand, navigation) as long as you keep calling the foundation ports / Riverpod
notifiers. The foundation package never imports a reference-app page.

## 5. Replacing the interaction flow

Implement `InteractionStrategy` and inject it through your adapter bundle.
The strategy only builds `DialogueRequest`; character, timbre, tone, habits and
memories stay in their own ports, so changing the flow does not change C1–C8.

## 6. Replacing / adding monetization (derived apps only)

The base never implements paywalls, ads or in-app purchases. Define your own
`UnlockCondition` source (subscription state, feature flag, etc.) and feed it to
`UnlockPolicyPort.evaluate`. The base only decides `locked / unlocked` and never
grants access on read failure. No payment UI belongs in the base codebase.

## 7. Stable extension points vs. do-not-change

| Stable (recommended) | Do not change |
|---|---|
| `personaType` + `extendedFields` | C1–C8 port method signatures |
| Theme / screens / branding | Five memory categories + `spaceId` model |
| `InteractionStrategy` implementations | Unlock status semantics (`locked`/`unlocked`) |
| Tone / habit values | `FoundationAdapters` interface shape |
| Real API adapters | Entity ids and relationships |
| Unlock condition sources | `StorageService` contract |

## 8. Package name check

Android `applicationId` and iOS `bundleIdentifier` must start with
`com.zizworks.`. Example: `com.zizworks.foundation.teacher` (used by `example/`).
Verify `android/app/build.gradle.kts` before building an extracted app.

## 9. Offline / no-key demo

`LocalAdapters` is scripted and needs no key or network. Device TTS/ASR are
optional: `flutter_tts` / `speech_to_text` failures degrade to text-only input
and output without breaking the chain. `RemoteAdapters` is a skeleton that
throws `UnimplementedError`; the state layer catches it and falls back to local.

## 10. Quality gate

Run `flutter analyze` and `flutter test` in `packages/foundation`, the reference
app root and `example/`. The foundation tests cover entities, JSON storage, all
local ports, the unlock state machine and the session event stream; the
reference app tests cover routing, three-state rendering, adapter degradation
and the no-key session path.
