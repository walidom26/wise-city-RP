#!/usr/bin/env python3
"""Generate original, license-clean WISE CITY RP vehicle GLBs.
All meshes are authored procedurally in this repository; no third-party model data.
Coordinate convention: X=width, Y=up, front=-Z. Units are metres.
"""
from __future__ import annotations
import json, math
from pathlib import Path
import numpy as np
import trimesh
from trimesh.visual.material import PBRMaterial

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets/models/vehicles'
CATALOG = json.loads((ROOT/'data/vehicles_catalog.json').read_text())

# body style parameters are deliberately distinct in silhouette and proportions.
SPECS = {
'compact_sedan': dict(style='sedan', length=4.18,width=1.78,height=1.43,wheelbase=2.55,hood=.88,cabin=1.62,roof=.55,boot=.78,paint='#386F9D',faction=None),
'economy_hatch': dict(style='hatch',length=3.72,width=1.68,height=1.48,wheelbase=2.42,hood=.70,cabin=1.92,roof=.62,boot=.35,paint='#D9B34A',faction=None),
'family_sedan': dict(style='sedan',length=4.62,width=1.83,height=1.48,wheelbase=2.72,hood=1.02,cabin=1.76,roof=.59,boot=.90,paint='#6F8B72',faction=None),
'sport_coupe': dict(style='coupe',length=4.35,width=1.91,height=1.27,wheelbase=2.66,hood=1.22,cabin=1.48,roof=.42,boot=.76,paint='#B52E32',faction=None),
'luxury_sedan': dict(style='luxury',length=5.08,width=1.94,height=1.52,wheelbase=3.02,hood=1.18,cabin=1.92,roof=.60,boot=1.05,paint='#202A38',faction=None),
'family_suv': dict(style='suv',length=4.78,width=1.96,height=1.86,wheelbase=2.82,hood=1.03,cabin=2.05,roof=.74,boot=.78,paint='#8A9292',faction=None),
'offroad_4x4': dict(style='offroad',length=4.52,width=1.94,height=1.92,wheelbase=2.68,hood=1.06,cabin=1.92,roof=.72,boot=.72,paint='#68734C',faction=None),
'pickup': dict(style='pickup',length=5.22,width=1.91,height=1.82,wheelbase=3.12,hood=1.02,cabin=1.52,roof=.62,boot=1.55,paint='#9A5737',faction=None),
'electric_sedan': dict(style='electric',length=4.74,width=1.88,height=1.43,wheelbase=2.91,hood=1.03,cabin=1.90,roof=.58,boot=.78,paint='#4B8E8B',faction=None),
'sport_motorcycle': dict(style='motorcycle',length=2.12,width=.78,height=1.18,wheelbase=1.42,hood=.32,cabin=.60,roof=.20,boot=.28,paint='#D63C30',faction=None),
'taxi_sedan': dict(style='taxi',length=4.48,width=1.82,height=1.50,wheelbase=2.70,hood=.96,cabin=1.76,roof=.60,boot=.84,paint='#E6B82E',faction='taxi'),
'delivery_van': dict(style='van',length=4.72,width=1.92,height=2.08,wheelbase=2.94,hood=.70,cabin=2.55,roof=.82,boot=.95,paint='#E5E5DC',faction=None),
'city_bus': dict(style='bus',length=10.2,width=2.48,height=3.18,wheelbase=5.25,hood=.85,cabin=8.6,roof=.22,boot=.75,paint='#D7DDE0',faction=None),
'cargo_truck': dict(style='truck',length=7.25,width=2.42,height=2.82,wheelbase=4.05,hood=1.18,cabin=2.25,roof=.62,boot=2.55,paint='#547C9A',faction=None),
'police_sedan': dict(style='police_sedan',length=4.72,width=1.88,height=1.53,wheelbase=2.78,hood=1.04,cabin=1.80,roof=.60,boot=.88,paint='#F0F0EB',faction='police'),
'police_suv': dict(style='police_suv',length=4.90,width=1.98,height=1.91,wheelbase=2.88,hood=1.08,cabin=2.08,roof=.75,boot=.82,paint='#E6E8E8',faction='police'),
'swat_van': dict(style='swat_van',length=5.45,width=2.08,height=2.35,wheelbase=3.35,hood=.86,cabin=3.0,roof=.86,boot=1.15,paint='#202A2B',faction='police'),
'army_transport': dict(style='military_truck',length=6.75,width=2.48,height=2.95,wheelbase=3.85,hood=1.10,cabin=1.95,roof=.68,boot=2.70,paint='#68734F',faction='army'),
'army_suv': dict(style='military_suv',length=4.82,width=2.02,height=1.98,wheelbase=2.84,hood=1.05,cabin=2.0,roof=.76,boot=.78,paint='#6B7650',faction='army'),
'guard_suv': dict(style='guard_suv',length=5.02,width=2.04,height=1.96,wheelbase=2.98,hood=1.12,cabin=2.10,roof=.76,boot=.84,paint='#202C36',faction='republican_guard'),
'guard_armored': dict(style='armored',length=6.20,width=2.55,height=2.62,wheelbase=3.72,hood=1.10,cabin=3.25,roof=.84,boot=1.45,paint='#45515B',faction='republican_guard'),
'ems_van': dict(style='ambulance',length=5.10,width=2.02,height=2.42,wheelbase=3.12,hood=.78,cabin=3.05,roof=.88,boot=1.05,paint='#F2F1E9',faction='ems'),
'fire_engine': dict(style='fire_engine',length=7.20,width=2.48,height=3.05,wheelbase=4.12,hood=1.20,cabin=2.25,roof=.75,boot=2.65,paint='#C62C25',faction='ems'),
'mechanic_tow': dict(style='tow_truck',length=6.05,width=2.34,height=2.55,wheelbase=3.55,hood=1.10,cabin=1.95,roof=.65,boot=2.35,paint='#D18A2D',faction='mechanic'),
'taxi_minivan': dict(style='minivan',length=4.92,width=1.94,height=1.88,wheelbase=2.95,hood=.82,cabin=2.35,roof=.72,boot=.85,paint='#D8B22D',faction='taxi'),
}


def mat(name, color, metallic=0.0, rough=.62, emissive=None):
    c = trimesh.visual.color.hex_to_rgba(color)
    return PBRMaterial(name=name, baseColorFactor=c, metallicFactor=metallic, roughnessFactor=rough,
                       emissiveFactor=emissive or [0,0,0])

PAINT = lambda c: mat('PaintMain', c, .28, .34)
GLASS = mat('TintedGlass', '#1B2B36', .12, .18)
RUBBER = mat('Rubber', '#151719', 0, .94)
RIM = mat('Alloy', '#AEB7BC', .78, .25)
CHROME = mat('Chrome', '#BFC6C9', .82, .22)
DARK = mat('TrimBlack', '#24282B', .12, .56)
LAMP = mat('Headlamp', '#F4E9C5', .05, .18, [0.8,0.72,0.48])
TAIL = mat('TailLamp', '#B51F24', .05, .22, [0.6,0.02,0.02])
BLUE = mat('EmergencyBlue', '#175DB7', .15, .2, [0.02,0.08,0.9])
RED = mat('EmergencyRed', '#D92B27', .15, .2, [0.9,0.01,0.01])
WHITE = mat('EmergencyWhite', '#F5F5EF', .1, .28)


def box_mesh(extents, center, material, name):
    m = trimesh.creation.box(extents=extents)
    m.apply_translation(center)
    m.visual = trimesh.visual.TextureVisuals(material=material)
    m.metadata['name'] = name
    return m


def cylinder(radius, height, center, axis, material, name, sections=20):
    m = trimesh.creation.cylinder(radius=radius, height=height, sections=sections)
    # default cylinder along Z; rotate to desired axis
    if axis == 'x': m.apply_transform(trimesh.transformations.rotation_matrix(math.pi/2, [0,1,0]))
    m.apply_translation(center)
    m.visual = trimesh.visual.TextureVisuals(material=material)
    m.metadata['name'] = name
    return m


def loft_body(length, width, bottom, top, material, name, style):
    # station positions front->rear; front is negative Z. Profile variation creates silhouette.
    half = length/2
    if style in ('bus','truck','military_truck','fire_engine','tow_truck','armored'):
        stations=[(-half,width*.78,bottom+.12,top*.78),(-half*.82,width*.5,bottom,top),(-half*.48,width*.5,bottom,top), (half*.48,width*.5,bottom,top),(half*.88,width*.48,bottom,top),(half,width*.42,bottom+.12,top*.78)]
    elif style in ('suv','offroad','police_suv','military_suv','guard_suv','swat_van','ambulance','van','minivan'):
        stations=[(-half,width*.72,bottom+.12,top*.80),(-half*.82,width*.5,bottom,top),(-half*.35,width*.5,bottom,top),(half*.36,width*.5,bottom,top),(half*.84,width*.49,bottom,top),(half,width*.43,bottom+.12,top*.78)]
    elif style=='motorcycle':
        stations=[(-half,width*.22,bottom+.08,top*.65),(-half*.72,width*.5,bottom,top),(0,width*.36,bottom,top*.72),(half*.70,width*.5,bottom,top),(half,width*.22,bottom+.08,top*.65)]
    else:
        stations=[(-half,width*.36,bottom+.15,top*.70),(-half*.82,width*.5,bottom,top*.86),(-half*.42,width*.5,bottom,top),(half*.35,width*.5,bottom,top),(half*.82,width*.47,bottom+.02,top*.84),(half,width*.34,bottom+.15,top*.68)]
    verts=[]
    for z,w,y0,y1 in stations:
        verts += [[-w,y0,z],[w,y0,z],[w,y1,z],[-w,y1,z]]
    faces=[]
    # end caps
    faces += [[0,3,2],[0,2,1]]
    for i in range(len(stations)-1):
        a=i*4; b=(i+1)*4
        for j in range(4):
            j2=(j+1)%4
            faces.append([a+j,b+j,b+j2]); faces.append([a+j,b+j2,a+j2])
    a=(len(stations)-1)*4
    faces += [[a,a+1,a+2],[a,a+2,a+3]]
    m=trimesh.Trimesh(vertices=np.array(verts),faces=np.array(faces),process=True)
    m.visual=trimesh.visual.TextureVisuals(material=material)
    m.metadata['name']=name
    return m


def add_window(scene, x, y, z, w, h, material, name, angle=0):
    mesh=box_mesh((.035,h,w),(x,y,z),material,name)
    if angle:
        mesh.apply_transform(trimesh.transformations.rotation_matrix(angle,[1,0,0],point=[x,y,z]))
    scene.add_geometry(mesh,node_name=name,geom_name=name)


def make_vehicle(model):
    s=SPECS[model['id']]; style=s['style']; L=s['length']; W=s['width']; H=s['height']
    scene=trimesh.Scene(); paint=PAINT(s['paint'])
    if style=='motorcycle':
        # two exposed wheels, central frame, tank, fairing, handlebar and seat
        for z in [-s['wheelbase']/2,s['wheelbase']/2]:
            scene.add_geometry(cylinder(.34,.14,(0,.38,z),'x',RUBBER,'Tyre'))
            scene.add_geometry(cylinder(.22,.16,(0,.38,z),'x',RIM,'Rim'))
        scene.add_geometry(box_mesh((.16,.58,1.12),(0,.72,0),DARK,'Frame'))
        scene.add_geometry(box_mesh((.66,.42,.72),(0,1.0,-.12),paint,'FuelTank'))
        scene.add_geometry(box_mesh((.42,.20,.62),(0,1.08,.54),DARK,'Seat'))
        scene.add_geometry(box_mesh((.46,.52,.35),(0,1.18,-.65),paint,'FrontFairing'))
        scene.add_geometry(box_mesh((.85,.08,.12),(0,1.48,-.63),CHROME,'Handlebar'))
        scene.add_geometry(box_mesh((.48,.12,.08),(0,1.38,-.83),LAMP,'Headlamp'))
        return scene
    bottom=.38 if H<1.7 else .48
    body_top=H*.60 if style not in ('bus','truck','military_truck','fire_engine','armored','ambulance','van','swat_van') else H*.58
    scene.add_geometry(loft_body(L,W,bottom,body_top,paint,'MainBody',style))
    # cabin shape, deliberately different profile for sedan/hatch/coupe/SUV/truck
    if style in ('bus','truck','military_truck','fire_engine','tow_truck','armored'):
        cab_len=min(s['cabin'],L*.72); cab_h=H*.40; cab_z=-L*.5+min(s['hood'],L*.22)+cab_len*.5
        cab_w=W*.88
        scene.add_geometry(box_mesh((cab_w,cab_h,cab_len),(0,body_top+cab_h*.48,cab_z),paint,'CabinPaint'))
        # broad windscreen and side glazing
        scene.add_geometry(box_mesh((cab_w*.88,cab_h*.62,.045),(0,body_top+cab_h*.48,cab_z-cab_len*.5-.025),GLASS,'Windshield'))
        for side in [-1,1]:
            scene.add_geometry(box_mesh((.035,cab_h*.62,cab_len*.76),(side*(cab_w*.5+.018),body_top+cab_h*.49,cab_z),GLASS,'SideGlass'))
    else:
        cab_len=s['cabin']; cab_h=max(.42,H*.34); cab_z=-L*.5+s['hood']+cab_len*.5
        cab_w=W*(.82 if style in ('suv','offroad','police_suv','military_suv','guard_suv') else .78)
        roof_y=body_top+cab_h*.88
        # roof is shorter/lower on coupe and longer/higher on hatch
        scene.add_geometry(box_mesh((cab_w,cab_h*.72,cab_len),(0,body_top+cab_h*.48,cab_z),paint,'CabinPaint'))
        scene.add_geometry(box_mesh((cab_w*.91,cab_h*.50,.045),(0,body_top+cab_h*.54,cab_z-cab_len*.5-.025),GLASS,'Windshield'))
        scene.add_geometry(box_mesh((cab_w*.91,cab_h*.50,.045),(0,body_top+cab_h*.54,cab_z+cab_len*.5+.025),GLASS,'RearGlass'))
        for side in [-1,1]:
            # side windows split at B pillar, creating recognizable door glass geometry
            for offset in [-.24,.24]:
                z=cab_z+offset*cab_len
                scene.add_geometry(box_mesh((.035,cab_h*.52,cab_len*.42),(side*(cab_w*.5+.018),body_top+cab_h*.53,z),GLASS,'SideWindow'))
        scene.add_geometry(box_mesh((cab_w*.96,.10,cab_len*.94),(0,roof_y,cab_z),paint,'Roof'))
    # wheels: axle locations based on wheelbase, sized to class
    wheel_r=.34 if H<1.7 else (.46 if H<2.3 else .55)
    if style in ('bus','truck','military_truck','fire_engine','tow_truck','armored'):
        axles=[-s['wheelbase']*.5, s['wheelbase']*.5]
        if style in ('truck','military_truck','fire_engine','tow_truck','armored'): axles=[-s['wheelbase']*.5, s['wheelbase']*.22, s['wheelbase']*.5]
    else: axles=[-s['wheelbase']*.5,s['wheelbase']*.5]
    for z in axles:
        for side in [-1,1]:
            x=side*(W*.5+.035)
            scene.add_geometry(cylinder(wheel_r,.22,(x,wheel_r,z),'x',RUBBER,'Tyre'))
            scene.add_geometry(cylinder(wheel_r*.60,.235,(x+side*.015,wheel_r,z),'x',RIM,'AlloyWheel'))
            scene.add_geometry(cylinder(wheel_r*.18,.245,(x+side*.025,wheel_r,z),'x',CHROME,'Hub'))
    # headlights, tail lamps, grille and bumpers
    for side in [-1,1]:
        scene.add_geometry(box_mesh((.34,.16,.08),(side*W*.31,bottom+.30,-L*.5-.035),LAMP,'Headlamp'))
        scene.add_geometry(box_mesh((.28,.19,.08),(side*W*.32,bottom+.30,L*.5+.035),TAIL,'TailLamp'))
    scene.add_geometry(box_mesh((W*.32,.25,.10),(0,bottom+.24,-L*.5-.055),DARK,'FrontGrille'))
    scene.add_geometry(box_mesh((W*.94,.16,.16),(0,bottom+.08,-L*.5),DARK,'FrontBumper'))
    scene.add_geometry(box_mesh((W*.94,.16,.16),(0,bottom+.08,L*.5),DARK,'RearBumper'))
    # mirrors and door handles
    for side in [-1,1]:
        scene.add_geometry(box_mesh((.22,.12,.16),(side*(W*.48),body_top+.24,-L*.12),DARK,'Mirror'))
        for z in [-L*.08,L*.22]:
            scene.add_geometry(box_mesh((.035,.045,.16),(side*(W*.50),body_top*.70,z),CHROME,'DoorHandle'))
    # class-specific payloads and silhouettes
    if style in ('pickup','truck','military_truck','fire_engine','tow_truck','armored','bus'):
        cargo_len=L*.38 if style!='bus' else L*.58
        cargo_z=L*.5-cargo_len*.5-.10
        cargo_h=H*.30 if style!='bus' else H*.16
        cargo_mat=paint if style in ('fire_engine','military_truck','armored') else DARK
        scene.add_geometry(box_mesh((W*.90,cargo_h,cargo_len),(0,body_top+cargo_h*.48,cargo_z),cargo_mat,'CargoBody'))
        if style=='fire_engine':
            scene.add_geometry(box_mesh((W*.82,.12,cargo_len*.88),(0,body_top+cargo_h*.55,cargo_z),WHITE,'FireStripe'))
            scene.add_geometry(box_mesh((.10,.12,cargo_len*.65),(W*.46,body_top+cargo_h*.60,cargo_z),CHROME,'EquipmentRail'))
        if style=='tow_truck':
            scene.add_geometry(box_mesh((.12,H*.46,.12),(0,H*.76,L*.23),CHROME,'TowBoom'))
            scene.add_geometry(box_mesh((.14,.10,L*.30),(0,H*.54,L*.24),DARK,'TowArm'))
        if style=='bus':
            # repeated tall passenger windows along both sides
            for side in [-1,1]:
                for i in range(7):
                    z=-L*.32+i*L*.09
                    scene.add_geometry(box_mesh((.04,H*.34,L*.075),(side*(W*.5+.025),H*.64,z),GLASS,'PassengerWindow'))
            scene.add_geometry(box_mesh((W*.94,.12,.10),(0,H*.30,-L*.5-.06),DARK,'BusFront'))
    if style=='pickup':
        scene.add_geometry(box_mesh((W*.86,.14,L*.28),(0,body_top+.14,L*.34),DARK,'PickupBed'))
        for side in [-1,1]: scene.add_geometry(box_mesh((.10,.48,L*.32),(side*W*.43,body_top+.36,L*.34),paint,'BedSide'))
    if style in ('police_sedan','police_suv','swat_van'):
        # lightbar and original two-tone police livery
        scene.add_geometry(box_mesh((W*.48,.10,.28),(0,H*.90,-.04),DARK,'LightbarBase'))
        scene.add_geometry(box_mesh((W*.20,.16,.24),(-W*.15,H*.92,-.04),BLUE,'BlueBeacon'))
        scene.add_geometry(box_mesh((W*.20,.16,.24),(W*.15,H*.92,-.04),RED,'RedBeacon'))
        if style!='swat_van':
            for side in [-1,1]: scene.add_geometry(box_mesh((.04,.30,L*.22),(side*(W*.5+.02),body_top*.55,0),DARK,'PoliceStripe'))
    if style in ('military_truck','military_suv','guard_suv','armored'):
        for side in [-1,1]:
            scene.add_geometry(box_mesh((.045,.25,L*.28),(side*(W*.5+.02),body_top*.48,.02),DARK,'TacticalStripe'))
        if style=='armored':
            for side in [-1,1]:
                scene.add_geometry(box_mesh((.08,.40,.50),(side*(W*.5+.04),H*.68,-.30),DARK,'ArmoredWindow'))
    if style in ('ambulance','fire_engine'):
        scene.add_geometry(box_mesh((.22,.22,.24),(0,H*.92,-.06),RED,'MedicalBeacon'))
        scene.add_geometry(box_mesh((.07,.36,.045),(0,H*.65,L*.05),RED,'MedicalCrossV'))
        scene.add_geometry(box_mesh((.36,.07,.045),(0,H*.65,L*.05),RED,'MedicalCrossH'))
    if style=='taxi':
        scene.add_geometry(box_mesh((.55,.16,.34),(0,H*.90,-.03),DARK,'TaxiSign'))
    if style=='minivan':
        scene.add_geometry(box_mesh((W*.90,.09,.16),(0,H*.90,0),CHROME,'RoofRail'))
    if style=='electric':
        scene.add_geometry(box_mesh((W*.48,.08,.07),(0,bottom+.30,-L*.5-.07),CHROME,'EVLightBar'))
    # export stable GLB
    return scene


def main():
    OUT.mkdir(parents=True,exist_ok=True)
    records=[]
    for model in CATALOG['models']:
        scene=make_vehicle(model)
        path=OUT/(model['id']+'.glb')
        data=scene.export(file_type='glb')
        path.write_bytes(data)
        loaded=trimesh.load(path,force='scene')
        bounds=loaded.bounds
        ext=(bounds[1]-bounds[0]).round(3).tolist()
        records.append({'id':model['id'],'label_ar':model['label_ar'],'class':model['class'],'faction':model.get('faction'),
          'price':model.get('price',0),'seats':model.get('seats',4),'max_speed':model.get('max_speed_mps',42),
          'path':f'res://assets/models/vehicles/{model["id"]}.glb','dimensions_m':ext,
          'geometry_count':len(loaded.geometry),'faces':sum(len(g.faces) for g in loaded.geometry.values()),
          'license':'Original WISE CITY RP procedural asset; generated in-project; no third-party model source.'})
        print(model['id'],len(data),ext,records[-1]['faces'])
    manifest={'schema':'wise-city-vehicle-assets-v1','coordinate_system':'X width, Y up, front=-Z; metres',
      'license_policy':'Original procedural geometry generated for WISE CITY RP. No third-party mesh data.',
      'count':len(records),'vehicles':records}
    (OUT/'vehicle_asset_manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n')

if __name__=='__main__': main()
