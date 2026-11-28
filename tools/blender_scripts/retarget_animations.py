#!/usr/bin/env python3
"""
Blender script to retarget Mixamo animations to standard rig (Metahuman/Ready Player Me compatible).
Run in GitHub Codespaces with Blender.
"""

import bpy
import os
import sys
import json
import argparse
from pathlib import Path
from typing import Dict, List, Optional

class AnimationRetargeter:
    def __init__(self, config: Dict):
        self.config = config
        self.source_rig = None
        self.target_rig = None
        self.bone_mapping = {}
        
    def clear_scene(self):
        bpy.ops.object.select_all(action='SELECT')
        bpy.ops.object.delete(use_global=False)
        for block in bpy.data.actions:
            if block.users == 0:
                bpy.data.actions.remove(block)
    
    def load_rig(self, filepath: str, rig_name: str) -> Optional[bpy.types.Object]:
        """Load rig from file"""
        ext = Path(filepath).suffix.lower()
        
        try:
            if ext in ['.glb', '.gltf']:
                bpy.ops.import_scene.gltf(filepath=filepath)
            elif ext == '.fbx':
                bpy.ops.import_scene.fbx(filepath=filepath)
            elif ext == '.blend':
                bpy.ops.wm.open_mainfile(filepath=filepath)
            else:
                return None
                
            # Find armature
            for obj in bpy.context.selected_objects:
                if obj.type == 'ARMATURE':
                    obj.name = rig_name
                    return obj
                    
            # Check children
            for obj in bpy.context.selected_objects:
                for child in obj.children_recursive:
                    if child.type == 'ARMATURE':
                        child.name = rig_name
                        return child
                        
        except Exception as e:
            print(f"Failed to load rig {filepath}: {e}")
            
        return None
    
    def setup_bone_mapping(self, source: bpy.types.Object, target: bpy.types.Object, mapping_type: str = 'mixamo_to_metahuman'):
        """Create bone mapping between source and target rigs"""
        
        # Standard Mixamo bone names
        mixamo_bones = {
            'hips': 'mixamorig:Hips',
            'spine': 'mixamorig:Spine',
            'spine1': 'mixamorig:Spine1',
            'spine2': 'mixamorig:Spine2',
            'neck': 'mixamorig:Neck',
            'head': 'mixamorig:Head',
            'left_shoulder': 'mixamorig:LeftShoulder',
            'left_arm': 'mixamorig:LeftArm',
            'left_forearm': 'mixamorig:LeftForeArm',
            'left_hand': 'mixamorig:LeftHand',
            'left_fingers': 'mixamorig:LeftHandIndex1',  # Approximate
            'right_shoulder': 'mixamorig:RightShoulder',
            'right_arm': 'mixamorig:RightArm',
            'right_forearm': 'mixamorig:RightForeArm',
            'right_hand': 'mixamorig:RightHand',
            'right_fingers': 'mixamorig:RightHandIndex1',
            'left_up_leg': 'mixamorig:LeftUpLeg',
            'left_leg': 'mixamorig:LeftLeg',
            'left_foot': 'mixamorig:LeftFoot',
            'left_toes': 'mixamorig:LeftToeBase',
            'right_up_leg': 'mixamorig:RightUpLeg',
            'right_leg': 'mixamorig:RightLeg',
            'right_foot': 'mixamorig:RightFoot',
            'right_toes': 'mixamorig:RightToeBase',
        }
        
        # Metahuman bone names (standard)
        metahuman_bones = {
            'hips': 'root',
            'spine': 'spine_01',
            'spine1': 'spine_02',
            'spine2': 'spine_03',
            'neck': 'neck_01',
            'head': 'head',
            'left_shoulder': 'clavicle_l',
            'left_arm': 'upperarm_l',
            'left_forearm': 'lowerarm_l',
            'left_hand': 'hand_l',
            'left_fingers': 'index_metacarpal_l',
            'right_shoulder': 'clavicle_r',
            'right_arm': 'upperarm_r',
            'right_forearm': 'lowerarm_r',
            'right_hand': 'hand_r',
            'right_fingers': 'index_metacarpal_r',
            'left_up_leg': 'thigh_l',
            'left_leg': 'calf_l',
            'left_foot': 'foot_l',
            'left_toes': 'ball_l',
            'right_up_leg': 'thigh_r',
            'right_leg': 'calf_r',
            'right_foot': 'foot_r',
            'right_toes': 'ball_r',
        }
        
        if mapping_type == 'mixamo_to_metahuman':
            self.bone_mapping = {}
            for std_name, mixamo_name in mixamo_bones.items():
                metahuman_name = metahuman_bones.get(std_name)
                if metahuman_name:
                    # Check if bones exist
                    src_bone = source.data.bones.get(mixamo_name)
                    tgt_bone = target.data.bones.get(metahuman_name)
                    if src_bone and tgt_bone:
                        self.bone_mapping[mixamo_name] = metahuman_name
                        
        print(f"Created {len(self.bone_mapping)} bone mappings")
    
    def retarget_animation(self, action: bpy.types.Action, source_rig: bpy.types.Object, target_rig: bpy.types.Object) -> bpy.types.Action:
        """Retarget single animation from source to target rig"""
        
        # Create new action for target
        new_action = bpy.data.actions.new(name=f"{action.name}_retargeted")
        new_action.use_fake_user = True
        
        # Set target rig as active
        bpy.context.view_layer.objects.active = target_rig
        target_rig.animation_data_create()
        target_rig.animation_data.action = new_action
        
        # Enter pose mode
        bpy.ops.object.mode_set(mode='POSE')
        
        # For each bone in mapping, copy transforms
        for src_name, tgt_name in self.bone_mapping.items():
            src_bone = source_rig.pose.bones.get(src_name)
            tgt_bone = target_rig.pose.bones.get(tgt_name)
            
            if not src_bone or not tgt_bone:
                continue
            
            # Copy keyframes
            for fcu in action.fcurves:
                if fcu.data_path.startswith(f'pose.bones["{src_name}"]'):
                    # Create corresponding fcurve for target
                    new_path = fcu.data_path.replace(src_name, tgt_name)
                    new_fcu = new_action.fcurves.new(new_path, index=fcu.array_index)
                    new_fcu.keyframe_points.add(len(fcu.keyframe_points))
                    
                    for i, kp in enumerate(fcu.keyframe_points):
                        new_fcu.keyframe_points[i].co = kp.co.copy()
                        new_fcu.keyframe_points[i].interpolation = kp.interpolation
                        new_fcu.keyframe_points[i].handle_left = kp.handle_left.copy()
                        new_fcu.keyframe_points[i].handle_right = kp.handle_right.copy()
                        
                    new_fcu.update()
        
        bpy.ops.object.mode_set(mode='OBJECT')
        return new_action
    
    def process_animation_folder(self, input_dir: str, output_dir: str, target_rig_path: str):
        """Process all animations in folder"""
        self.clear_scene()
        
        # Load target rig
        self.target_rig = self.load_rig(target_rig_path, "target_rig")
        if not self.target_rig:
            print("Failed to load target rig")
            return
            
        # Load source rig (first animation file usually has it)
        anim_files = list(Path(input_dir).rglob('*.fbx')) + list(Path(input_dir).rglob('*.glb'))
        if not anim_files:
            print("No animation files found")
            return
            
        # Use first file to get source rig
        self.source_rig = self.load_rig(str(anim_files[0]), "source_rig")
        if not self.source_rig:
            print("Failed to load source rig")
            return
            
        # Setup mapping
        self.setup_bone_mapping(self.source_rig, self.target_rig)
        
        # Process each animation
        os.makedirs(output_dir, exist_ok=True)
        
        for anim_file in anim_files:
            print(f"Processing {anim_file.name}...")
            
            # Import animation
            self.clear_scene()
            self.source_rig = self.load_rig(str(anim_file), "source_rig")
            if not self.source_rig:
                continue
                
            # Load target rig again
            self.target_rig = self.load_rig(target_rig_path, "target_rig")
            if not self.target_rig:
                continue
            
            # Get action
            if self.source_rig.animation_data and self.source_rig.animation_data.action:
                action = self.source_rig.animation_data.action
                new_action = self.retarget_animation(action, self.source_rig, self.target_rig)
                
                # Export retargeted animation
                output_path = os.path.join(output_dir, f"{anim_file.stem}_retargeted.fbx")
                self.export_animation(new_action, output_path)
                
                print(f"  ✓ Exported to {output_path}")
    
    def export_animation(self, action: bpy.types.Action, filepath: str):
        """Export animation as FBX"""
        # Ensure target rig has the action
        self.target_rig.animation_data.action = action
        
        bpy.ops.object.select_all(action='DESELECT')
        self.target_rig.select_set(True)
        bpy.context.view_layer.objects.active = self.target_rig
        
        bpy.ops.export_scene.fbx(
            filepath=filepath,
            use_selection=True,
            object_types={'ARMATURE'},
            use_armature_deform_only=True,
            add_leaf_bones=False,
            bake_anim=True,
            bake_anim_use_all_bones=True,
            bake_anim_use_nla_strips=False,
            bake_anim_use_all_actions=False,
            bake_anim_force_startend_keying=True,
        )

def main():
    parser = argparse.ArgumentParser(description='Retarget Mixamo animations to standard rig')
    parser.add_argument('--input-dir', required=True, help='Directory with Mixamo animations (FBX/GLB)')
    parser.add_argument('--target-rig', required=True, help='Path to target rig (Metahuman/RPM compatible)')
    parser.add_argument('--output-dir', required=True, help='Output directory for retargeted animations')
    parser.add_argument('--mapping', default='mixamo_to_metahuman', help='Bone mapping type')
    args = parser.parse_args()
    
    config = {'mapping': args.mapping}
    retargeter = AnimationRetargeter(config)
    retargeter.process_animation_folder(args.input_dir, args.output_dir, args.target_rig)
    
    print("\nRetargeting complete!")

if __name__ == '__main__':
    main()
