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

The exporter reads the saved pose for the Mii's gender and applies matching bone rotations, translations, and scale values to the exported skeleton. It also applies the saved belly amount to the exported body mesh and abdomen/torso bone where a compatible skinned mesh is available. The custom pose option requires a saved pose in the same browser profile.

## Compatibility notes

- Presets are procedural bone transforms, not additional animation clips embedded in the body-model assets.
- Pose orientation can vary between rigs because their local bone axes differ.
- Use the Custom Pose Maker controls to fine-tune a preset for a particular body model before saving and exporting.

## Free head and torso direction

The Custom Pose Maker includes quick-select buttons for the head and torso. Select either target, then use the X, Y and Z rotation sliders. Each axis now covers -360° through +360°, so you can turn the selected part in any rotational direction. The same three-axis controls remain available for every other editable bone.

## Custom belly slider

The belly control supports a configurable minimum, maximum and step size. Set the values under **Custom slider range**, then choose **Save slider settings**. The selected belly value and slider configuration are saved locally per Mii gender and persist when the editor is reopened. **Reset all** resets bone transforms but intentionally keeps the saved belly setting.

The belly shape is applied to the body mesh when a compatible skinned body mesh is available, with an abdomen/torso bone-scale fallback. Saved custom pose presets include the belly value and slider configuration, and GLB export applies the saved belly deformation to the exported body mesh.
