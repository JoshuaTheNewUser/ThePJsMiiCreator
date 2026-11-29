# Expanded Pose Library

The editor's Custom Pose Maker includes a starter library of classic Mii-inspired and humanoid poses.

## Built-in poses

**Classic Mii**
- Wave
- Cheer
- Hands on hips
- Bow
- Victory
- Curious

**Humanoid**
- Arms crossed
- Thinking
- Pointing
- Running
- Dance
- Seated

Presets are applied to the live 3D skeleton. Bone aliases are used to match common rig names across supported body models; rigs with different bone naming may only apply part of a preset.

## Use in the editor

1. Open a Mii in the editor and open **Custom Pose Maker**.
2. In **Pose Library**, choose a preset and select **Apply pose**.
3. Adjust individual bones if needed.
4. Select **Save preset** to store the current pose in this browser for the current Mii gender.

The existing pose JSON import/export, mirror, animation timeline, and .miianim import workflows remain available.

## Export as GLB

1. Open **Custom Pose Maker**, apply or edit a pose, and select **Save preset**.
2. Open the 3D model export dialog and choose **Whole body**.
3. Under **Pose**, select **Custom pose (saved in editor)**.
4. Export the GLB.

The exporter reads the saved pose for the Mii's gender and applies matching bone rotations, translations, and scale values to the exported skeleton. The custom pose option requires a saved pose in the same browser profile. Mesh-only edits such as the abdomen vertex adjustment are not included in the custom skeleton pose export.

## Compatibility notes

- Presets are procedural bone transforms, not additional animation clips embedded in the body-model assets.
- Pose orientation can vary between rigs because their local bone axes differ.
- Use the Custom Pose Maker controls to fine-tune a preset for a particular body model before saving and exporting.
