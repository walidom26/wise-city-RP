#!/usr/bin/env python3
"""
Blender headless script for processing CC0 assets for WISE CITY RP.
Run in GitHub Codespaces or any machine with Blender installed.

Usage:
    blender -b -P process_cc0_assets.py -- --input-dir ./cc0_assets --output-dir ./processed_assets --config config.json
"""

import bpy
import bmesh
import os
import sys
import json
import argparse
import math
from pathlib import Path
from typing import Dict, List, Optional, Tuple

# Add current directory to path for imports
script_dir = os.path.dirname(os.path.abspath(__file__))
sys.path.append(script_dir)

class AssetProcessor:
    def __init__(self, config: Dict):
        self.config = config
        self.stats = {"processed": 0, "failed": 0, "skipped": 0}
        
    def clear_scene(self):
        """Remove all objects from scene"""
        bpy.ops.object.select_all(action='SELECT')
        bpy.ops.object.delete(use_global=False)
        
        # Clean orphan data
        for block in bpy.data.meshes:
            if block.users == 0:
                bpy.data.meshes.remove(block)
        for block in bpy.data.materials:
            if block.users == 0:
                bpy.data.materials.remove(block)
        for block in bpy.data.textures:
            if block.users == 0:
                bpy.data.textures.remove(block)
        for block in bpy.data.images:
            if block.users == 0:
                bpy.data.images.remove(block)
    
    def import_model(self, filepath: str) -> Optional[bpy.types.Object]:
        """Import GLB/GLTF/FBX/OBJ model"""
        ext = Path(filepath).suffix.lower()
        
        try:
            if ext in ['.glb', '.gltf']:
                bpy.ops.import_scene.gltf(filepath=filepath)
            elif ext == '.fbx':
                bpy.ops.import_scene.fbx(filepath=filepath)
            elif ext == '.obj':
                bpy.ops.import_scene.obj(filepath=filepath)
            else:
                print(f"Unsupported format: {ext}")
                return None
            
            # Get imported objects
            imported = [obj for obj in bpy.context.selected_objects]
            if not imported:
                return None
                
            # Join if multiple meshes
            if len(imported) > 1:
                bpy.context.view_layer.objects.active = imported[0]
                bpy.ops.object.join()
                imported = [bpy.context.active_object]
            
            return imported[0]
            
        except Exception as e:
            print(f"Import failed for {filepath}: {e}")
            return None
    
    def normalize_scale(self, obj: bpy.types.Object, target_size: float = 1.0) -> None:
        """Scale object to fit in target_size cube"""
        # Apply transforms
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        
        # Calculate bounds
        bbox = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
        min_co = Vector((min(v.x for v in bbox), min(v.y for v in bbox), min(v.z for v in bbox)))
        max_co = Vector((max(v.x for v in bbox), max(v.y for v in bbox), max(v.z for v in bbox)))
        size = max_co - min_co
        max_dim = max(size.x, size.y, size.z)
        
        if max_dim > 0:
            scale_factor = target_size / max_dim
            obj.scale = (scale_factor, scale_factor, scale_factor)
            bpy.ops.object.transform_apply(scale=True)
    
    def center_pivot(self, obj: bpy.types.Object, ground_level: bool = True) -> None:
        """Center pivot point at object center or bottom"""
        bpy.context.view_layer.objects.active = obj
        
        if ground_level:
            # Bottom center
            bbox = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
            min_z = min(v.z for v in bbox)
            center_x = sum(v.x for v in bbox) / 8
            center_y = sum(v.y for v in bbox) / 8
            cursor_pos = Vector((center_x, center_y, min_z))
        else:
            # Geometric center
            cursor_pos = obj.location
            
        bpy.context.scene.cursor.location = cursor_pos
        bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    
    def setup_materials_pbr(self, obj: bpy.types.Object, material_config: Dict) -> None:
        """Setup PBR materials for Godot compatibility"""
        for mat_slot in obj.material_slots:
            mat = mat_slot.material
            if not mat:
                continue
                
            # Enable nodes
            mat.use_nodes = True
            nodes = mat.node_tree.nodes
            links = mat.node_tree.links
            
            # Clear existing nodes
            nodes.clear()
            
            # Create Principled BSDF
            bsdf = nodes.new('ShaderNodeBsdfPrincipled')
            bsdf.location = (0, 0)
            
            # Output
            output = nodes.new('ShaderNodeOutputMaterial')
            output.location = (400, 0)
            links.new(bsdf.outputs['BSDF'], output.inputs['Surface'])
            
            # Set PBR properties for Godot
            bsdf.inputs['Metallic'].default_value = material_config.get('metallic', 0.0)
            bsdf.inputs['Roughness'].default_value = material_config.get('roughness', 0.5)
            bsdf.inputs['Specular'].default_value = material_config.get('specular', 0.5)
            bsdf.inputs['IOR'].default_value = material_config.get('ior', 1.5)
            
            # Try to find texture nodes
            self._connect_textures(nodes, links, bsdf, mat.name, material_config.get('texture_path', ''))
    
    def _connect_textures(self, nodes, links, bsdf, mat_name: str, texture_path: str):
        """Connect texture maps if they exist"""
        texture_types = {
            'albedo': ['Base Color', 'albedo', 'diffuse', 'color'],
            'normal': ['Normal', 'normal', 'nor'],
            'roughness': ['Roughness', 'rough', 'roughness'],
            'metallic': ['Metallic', 'metal', 'metallic'],
            'ao': ['Ambient Occlusion', 'ao', 'occlusion'],
            'emission': ['Emission', 'emit', 'emissive'],
        }
        
        # Search for textures in texture_path
        if not texture_path or not os.path.exists(texture_path):
            return
            
        for tex_type, keywords in texture_types.items():
            tex_file = self._find_texture(texture_path, mat_name, keywords)
            if tex_file:
                tex_node = nodes.new('ShaderNodeTexImage')
                tex_node.image = bpy.data.images.load(tex_file)
                tex_node.location = (-400, 0)
                
                if tex_type == 'normal':
                    normal_map = nodes.new('ShaderNodeNormalMap')
                    normal_map.location = (-200, 0)
                    links.new(tex_node.outputs['Color'], normal_map.inputs['Color'])
                    links.new(normal_map.outputs['Normal'], bsdf.inputs['Normal'])
                    tex_node.image.colorspace_settings.name = 'Non-Color'
                elif tex_type in ['roughness', 'metallic', 'ao']:
                    tex_node.image.colorspace_settings.name = 'Non-Color'
                    links.new(tex_node.outputs['Color'], bsdf.inputs[tex_type.capitalize()])
                else:
                    links.new(tex_node.outputs['Color'], bsdf.inputs[tex_type.capitalize()])
    
    def _find_texture(self, base_path: str, mat_name: str, keywords: List[str]) -> Optional[str]:
        """Find texture file matching keywords"""
        for root, dirs, files in os.walk(base_path):
            for f in files:
                if any(kw.lower() in f.lower() for kw in keywords):
                    if mat_name.lower() in f.lower() or True:  # Match any for now
                        return os.path.join(root, f)
        return None
    
    def generate_lods(self, obj: bpy.types.Object, lod_levels: List[float] = [0.5, 0.25, 0.1]) -> List[bpy.types.Object]:
        """Generate LOD meshes using decimate modifier"""
        lods = [obj]
        
        for i, ratio in enumerate(lod_levels):
            # Duplicate
            lod_obj = obj.copy()
            lod_obj.data = obj.data.copy()
            bpy.context.collection.objects.link(lod_obj)
            lod_obj.name = f"{obj.name}_lod{i+1}"
            
            # Apply decimate
            bpy.context.view_layer.objects.active = lod_obj
            mod = lod_obj.modifiers.new(name="Decimate", type='DECIMATE')
            mod.ratio = ratio
            mod.use_collapse_triangulate = True
            bpy.ops.object.modifier_apply(modifier="Decimate")
            
            lods.append(lod_obj)
        
        return lods
    
    def create_collision_mesh(self, obj: bpy.types.Object, collision_type: str = 'convex_hull') -> bpy.types.Object:
        """Create simplified collision mesh"""
        col_obj = obj.copy()
        col_obj.data = obj.data.copy()
        bpy.context.collection.objects.link(col_obj)
        col_obj.name = f"{obj.name}_col"
        
        bpy.context.view_layer.objects.active = col_obj
        
        if collision_type == 'convex_hull':
            mod = col_obj.modifiers.new(name="ConvexHull", type='DECIMATE')
            mod.ratio = 0.1
            mod.use_collapse_triangulate = True
            bpy.ops.object.modifier_apply(modifier="ConvexHull")
        elif collision_type == 'box':
            # Create bounding box
            bpy.ops.mesh.primitive_cube_add(size=1)
            box = bpy.context.active_object
            box.name = f"{obj.name}_col_box"
            
            # Fit to object bounds
            bbox = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
            min_co = Vector((min(v.x for v in bbox), min(v.y for v in bbox), min(v.z for v in bbox)))
            max_co = Vector((max(v.x for v in bbox), max(v.y for v in bbox), max(v.z for v in bbox)))
            center = (min_co + max_co) / 2
            size = max_co - min_co
            
            box.location = center
            box.scale = size / 2
            bpy.ops.object.transform_apply(location=True, scale=True)
            
            # Remove original collision object
            bpy.data.objects.remove(col_obj, do_unlink=True)
            return box
        
        return col_obj
    
    def optimize_for_mobile(self, obj: bpy.types.Object, max_tris: int = 10000) -> None:
        """Optimize mesh for mobile rendering"""
        # Triangulate
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.mesh.quads_convert_to_tris()
        bpy.ops.object.mode_set(mode='OBJECT')
        
        # Check triangle count
        tri_count = sum(len(p.vertices) for p in obj.data.polygons)
        
        if tri_count > max_tris:
            ratio = max_tris / tri_count
            mod = obj.modifiers.new(name="Optimize", type='DECIMATE')
            mod.ratio = ratio
            mod.use_collapse_triangulate = True
            bpy.ops.object.modifier_apply(modifier="Optimize")
    
    def setup_vehicle_rig(self, obj: bpy.types.Object, vehicle_type: str = 'car') -> None:
        """Setup vehicle hierarchy for Godot VehicleBody3D"""
        # Expected hierarchy:
        # vehicle_root
        #   ├── body (main mesh)
        #   ├── wheel_fl
        #   ├── wheel_fr
        #   ├── wheel_rl
        #   ├── wheel_rr
        #   ├── steering_wheel
        #   ├── door_fl
        #   ├── door_fr
        #   ├── door_rl
        #   ├── door_rr
        #   ├── hood
        #   ├── trunk
        #   └── suspension_* (visual only)
        
        # This would require the model to have properly named parts
        # For now, just ensure origin is at ground level center
        self.center_pivot(obj, ground_level=True)
        
        # Apply transforms
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    
    def setup_character_rig(self, obj: bpy.types.Object, target_rig: str = 'metahuman') -> None:
        """Prepare character for retargeting to standard rig"""
        # Ensure T-pose or A-pose
        # Scale to standard height (1.8m)
        self.normalize_scale(obj, target_size=1.8)
        
        # Center at feet
        self.center_pivot(obj, ground_level=True)
        
        # Apply transforms
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        
        # Rename bones to standard if armature exists
        for child in obj.children:
            if child.type == 'ARMATURE':
                self._standardize_bone_names(child, target_rig)
    
    def _standardize_bone_names(self, armature: bpy.types.Object, target_rig: str):
        """Rename bones to match target rig standard"""
        bone_mapping = {
            'metahuman': {
                'root': 'root',
                'pelvis': 'pelvis',
                'spine_01': 'spine_01',
                'spine_02': 'spine_02',
                'spine_03': 'spine_03',
                'neck_01': 'neck_01',
                'head': 'head',
                'clavicle_l': 'clavicle_l',
                'upperarm_l': 'upperarm_l',
                'lowerarm_l': 'lowerarm_l',
                'hand_l': 'hand_l',
                'clavicle_r': 'clavicle_r',
                'upperarm_r': 'upperarm_r',
                'lowerarm_r': 'lowerarm_r',
                'hand_r': 'hand_r',
                'thigh_l': 'thigh_l',
                'calf_l': 'calf_l',
                'foot_l': 'foot_l',
                'ball_l': 'ball_l',
                'thigh_r': 'thigh_r',
                'calf_r': 'calf_r',
                'foot_r': 'foot_r',
                'ball_r': 'ball_r',
            }
        }
        
        mapping = bone_mapping.get(target_rig, {})
        bpy.context.view_layer.objects.active = armature
        bpy.ops.object.mode_set(mode='EDIT')
        
        for bone in armature.data.edit_bones:
            if bone.name.lower() in mapping:
                bone.name = mapping[bone.name.lower()]
        
        bpy.ops.object.mode_set(mode='OBJECT')
    
    def export_gltf(self, obj: bpy.types.Object, output_path: str, export_lods: bool = True) -> bool:
        """Export as GLB for Godot"""
        try:
            # Select object and children
            bpy.ops.object.select_all(action='DESELECT')
            obj.select_set(True)
            
            if export_lods:
                for child in obj.children:
                    child.select_set(True)
            
            bpy.context.view_layer.objects.active = obj
            
            bpy.ops.export_scene.gltf(
                filepath=output_path,
                export_format='GLB',
                use_selection=True,
                export_apply=True,
                export_yup=True,
                export_tangents=True,
                export_materials='EXPORT',
                export_colors=True,
                export_cameras=False,
                export_lights=False,
                export_extras=True,
            )
            return True
        except Exception as e:
            print(f"Export failed: {e}")
            return False
    
    def process_asset(self, input_path: str, output_dir: str, asset_type: str, config: Dict) -> bool:
        """Complete processing pipeline for one asset"""
        self.clear_scene()
        
        # Import
        obj = self.import_model(input_path)
        if not obj:
            return False
        
        obj.name = Path(input_path).stem
        
        # Type-specific processing
        if asset_type == 'vehicle':
            self.setup_vehicle_rig(obj, config.get('vehicle_type', 'car'))
            self.optimize_for_mobile(obj, config.get('max_tris', 20000))
            
            # Generate LODs
            lods = self.generate_lods(obj, config.get('lod_ratios', [0.5, 0.25, 0.1]))
            
            # Collision
            col = self.create_collision_mesh(obj, config.get('collision_type', 'convex_hull'))
            
        elif asset_type == 'character':
            self.setup_character_rig(obj, config.get('target_rig', 'metahuman'))
            self.optimize_for_mobile(obj, config.get('max_tris', 15000))
            
        elif asset_type == 'building':
            self.optimize_for_mobile(obj, config.get('max_tris', 50000))
            col = self.create_collision_mesh(obj, 'box')
            
        elif asset_type == 'prop':
            self.optimize_for_mobile(obj, config.get('max_tris', 5000))
            col = self.create_collision_mesh(obj, 'convex_hull')
            
        else:
            self.optimize_for_mobile(obj, config.get('max_tris', 10000))
        
        # Materials
        mat_config = config.get('materials', {})
        self.setup_materials_pbr(obj, mat_config)
        
        # Export
        output_path = os.path.join(output_dir, f"{obj.name}.glb")
        os.makedirs(output_dir, exist_ok=True)
        
        success = self.export_gltf(obj, output_path, export_lods=True)
        
        if success:
            self.stats['processed'] += 1
            print(f"✓ Processed: {obj.name}")
        else:
            self.stats['failed'] += 1
            print(f"✗ Failed: {obj.name}")
            
        return success

def main():
    parser = argparse.ArgumentParser(description='Process CC0 assets for WISE CITY RP')
    parser.add_argument('--input-dir', required=True, help='Input directory with CC0 assets')
    parser.add_argument('--output-dir', required=True, help='Output directory for processed assets')
    parser.add_argument('--config', help='JSON config file')
    parser.add_argument('--asset-type', choices=['vehicle', 'character', 'building', 'prop', 'auto'], default='auto')
    parser.add_argument('--max-tris', type=int, help='Override max triangles')
    args = parser.parse_args()
    
    # Load config
    config = {}
    if args.config and os.path.exists(args.config):
        with open(args.config, 'r') as f:
            config = json.load(f)
    
    # Default configs per asset type
    default_configs = {
        'vehicle': {
            'max_tris': 20000,
            'lod_ratios': [0.5, 0.25, 0.1],
            'collision_type': 'convex_hull',
            'vehicle_type': 'car',
            'materials': {'metallic': 0.3, 'roughness': 0.4, 'specular': 0.5},
        },
        'character': {
            'max_tris': 15000,
            'target_rig': 'metahuman',
            'materials': {'metallic': 0.0, 'roughness': 0.6, 'specular': 0.3},
        },
        'building': {
            'max_tris': 50000,
            'materials': {'metallic': 0.1, 'roughness': 0.7, 'specular': 0.3},
        },
        'prop': {
            'max_tris': 5000,
            'materials': {'metallic': 0.2, 'roughness': 0.5, 'specular': 0.4},
        },
    }
    
    processor = AssetProcessor(config)
    
    # Find all model files
    input_path = Path(args.input_dir)
    model_extensions = ['.glb', '.gltf', '.fbx', '.obj']
    model_files = []
    
    for ext in model_extensions:
        model_files.extend(input_path.rglob(f'*{ext}'))
    
    print(f"Found {len(model_files)} model files")
    
    # Process each
    for model_file in model_files:
        # Determine asset type
        asset_type = args.asset_type
        if asset_type == 'auto':
            # Guess from path
            path_str = str(model_file).lower()
            if any(kw in path_str for kw in ['vehicle', 'car', 'truck', 'motorcycle', 'tank']):
                asset_type = 'vehicle'
            elif any(kw in path_str for kw in ['character', 'human', 'person', 'people']):
                asset_type = 'character'
            elif any(kw in path_str for kw in ['building', 'house', 'structure']):
                asset_type = 'building'
            else:
                asset_type = 'prop'
        
        asset_config = default_configs.get(asset_type, default_configs['prop']).copy()
        if args.max_tris:
            asset_config['max_tris'] = args.max_tris
        
        # Merge with user config
        asset_config.update(config.get(asset_type, {}))
        
        output_subdir = os.path.join(args.output_dir, asset_type + 's')
        processor.process_asset(str(model_file), output_subdir, asset_type, asset_config)
    
    # Print stats
    print("\n=== Processing Complete ===")
    print(f"Processed: {processor.stats['processed']}")
    print(f"Failed: {processor.stats['failed']}")
    print(f"Skipped: {processor.stats['skipped']}")

if __name__ == '__main__':
    # Import Vector for use in script
    from mathutils import Vector
    main()
