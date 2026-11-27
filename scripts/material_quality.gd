extends RefCounted
class_name WiseMaterialQuality

## Shared PBR tuning for WISE CITY RP. Uses existing licensed texture maps only.
## Keep the defaults mobile-friendly; do not enable expensive screen-space effects here.

static func configure_surface(
	material: StandardMaterial3D,
	profile: String,
	color_tex: Texture2D,
	normal_tex: Texture2D,
	roughness_tex: Texture2D
) -> StandardMaterial3D:
	material.albedo_texture = color_tex
	if normal_tex:
		material.normal_enabled = true
		material.normal_texture = normal_tex
		material.normal_scale = 0.72
	if roughness_tex:
		material.roughness_texture = roughness_tex

	material.uv1_triplanar = true
	material.uv1_triplanar_sharpness =  optimised_sharpness(profile)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	material.roughness = roughness_for(profile)
	material.metallic = metallic_for(profile)
	material.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_DISABLED
	return material


static func optimised_sharpness(profile: String) -> float:
	match profile:
		"asphalt": return 0.55
		"paving": return 0.65
		"concrete": return 0.6
		"grass": return 0.45
		_: return 0.6


static func roughness_for(profile: String) -> float:
	match profile:
		"asphalt": return 0.94
		"paving": return 0.82
		"concrete": return 0.88
		"grass": return 1.0
		_: return 0.9


static func metallic_for(profile: String) -> float:
	match profile:
		"asphalt", "paving", "concrete", "grass": return 0.0
		_: return 0.0
