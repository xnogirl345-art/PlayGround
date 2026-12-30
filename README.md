# NEON THREAD: Afterglow District

A playable, asset-free Godot 4 mobile-first 3D superhero prototype. All character, district geometry, neon signage, sky, and UI are generated from project scripts at runtime.

## Launch

1. Install Godot 4.2+ on Android (Godot Editor for Android is suitable) or desktop.
2. Copy/import this folder in Godot using **Import** and select `project.godot`.
3. Open the project and press **Run Project**. Main scene: `scenes/main.tscn`.
4. To deploy to Android, install the Android export templates in Godot, configure the Android SDK/export preset, then export an APK. The project uses the Compatibility renderer for broad device support.

## Controls

- **Android:** left virtual stick to move; hold RUN to sprint; JUMP to jump (double jump while airborne); WEB to trigger an aerial traversal impulse. Drag on the right half of the screen to orbit the camera.
- **Desktop:** WASD to move, Shift to sprint, Space to jump/double-jump; right mouse drag rotates the camera, mouse wheel adjusts distance.

## Included prototype

- Small city district with walkable streets, crosswalks, storefront-scale blocks, repeated windows, neon signs, plaza details, lamps, benches, rooftop ledges and distant skyline.
- Stylized masked heroine assembled from procedural low-poly primitives, white/pink oversized jacket, pink lenses, dark suit and pink/white sneakers.
- Third-person smooth camera, mobile touch HUD, animated thought-caption, responsive movement, double jump, simple landing/bob pose, and web-like traversal impulse with a short visual line.
- Night sky, fog, ambient light, one shadow-casting directional light, and emissive neon accents.

## Scope and honest limitations

This is a working first playable prototype, not a full production open-world game. The district is a fixed handcrafted procedural block rather than streamed, buildings are simplified primitives, and the character is a recognizable blockout rather than a rigged model. The WEB button is a brief forward/up traversal boost and visual web line, **not** a tethered rope simulation. Wall-running/climbing, combat, missions, full cutscenes/dialogue, true cloth simulation, detailed skeletal animation, traffic/crowds, and a production LOD/occlusion pipeline are not implemented. Those systems need authored animation/assets and additional design/testing. Current mobile-friendly choices include no external assets, primitive geometry, one real-time shadow light, simplified collision, Compatibility renderer, and a compact scene.

## Structure

- `scenes/main.tscn`, `player.tscn`, `city.tscn`, `ui.tscn`
- `scripts/main.gd`, `player_controller.gd`, `camera_controller.gd`, `city_generator.gd`, `mobile_controls.gd`, `animation_controller.gd`, `web_swing.gd`
