# GRAND CITY 7 MOBILE — Prototype 0.1.0

An original, small 3D open-world driving prototype for Android, built with Godot 4.7.2 and GDScript.

## What is implemented

- Procedurally generated starter district of Nova City.
- Third-person player with walking, running, jumping and camera rotation.
- A drivable starter car with acceleration, braking, reverse and steering.
- Enter/exit vehicle interaction.
- On-screen mobile joystick and action buttons.
- First mission marker with a real proximity completion condition.
- $250 mission reward and local save file.
- Android export preset and GitHub Actions APK workflow.

This is the first playable foundation, **not** a finished GTA-scale game. The city is made from simple geometry and is intended to be replaced gradually with optimized original Blender assets, animations, traffic, NPCs, missions and polished UI.

## Open in Godot

1. Download and install **Godot 4.7.2 Standard** (not .NET).
2. Import this folder using `project.godot`.
3. Press Play (F6/F5) to run the prototype.
4. Desktop controls: WASD, Shift, Space, E. Hold right mouse button and move to rotate the camera.
5. On touch screens: left joystick moves; right-side buttons run, jump, interact, accelerate, brake and steer. Swipe the right half to rotate the camera.

## Build APK using GitHub (phone-only workflow)

1. Create a new GitHub repository.
2. Upload the **contents** of this folder (not the ZIP file itself) to the repository root.
3. Open the repository's **Actions** tab.
4. Select **Build Android APK** and tap **Run workflow**. A push to `main`/`master` also starts a build.
5. When the run finishes with a green check, open it and download the artifact named `GrandCity7Mobile-Android-APK`.
6. Extract the artifact ZIP to get `GrandCity7Mobile.apk`.

The workflow uses Godot 4.7.2, official Godot export templates via the setup action, Java 17 and Android SDK. The first run may take several minutes.

## Important build notes

- The Android export preset uses the package ID `org.novacity.grandcity7`.
- The APK is unsigned for store release; Android can install a debug-export APK for testing. A Play Store release needs a properly configured signing key.
- GitHub Actions is the build machine. You do not need a PC to trigger the workflow from the GitHub Android app or mobile browser.
- If the workflow fails, open the failed step and copy the error log for diagnosis.

## Project structure

```text
project.godot
export_presets.cfg
scenes/
  main.tscn
scripts/
  main.gd
  player.gd
  car.gd
  hud.gd
  joystick.gd
.github/
  workflows/
    android.yml
```

## License

Original prototype code. Add licenses/attributions for any external assets introduced later.
