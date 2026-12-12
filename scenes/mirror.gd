
extends Node3D

@export_group("Mirror Appearance")
@export_range(0.0, 2.0) var brightness: float = 0.75
@export_range(0.0, 1.0) var metallic: float = 1.0
@export_range(0.0, 1.0) var roughness: float = 0.025
@export_range(0.0, 1.0) var surface_strength: float = 0.18
@export_range(0.5, 2.0) var contrast: float = 1.1
@export var mirror_tint: Color = Color(0.96, 0.98, 1.0)

@export_group("Mirror Camera")
@export var camera_offset: float = 0.15
@export var movement_strength: float = 0.5
@export var mirror_fov: float = 75.0
@export var resolution: Vector2i = Vector2i(1024, 512)

@onready var mirror_mesh: MeshInstance3D = $MeshInstance3D
@onready var viewport: SubViewport = $SubViewport
@onready var mirror_camera: Camera3D = $SubViewport/Camera3D

var mirror_material: ShaderMaterial


func _ready():
	# Configure the mirror viewport.
	viewport.size = resolution
	viewport.own_world_3d = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	# Prevent the mirror from reflecting itself.
	mirror_mesh.layers = 1 << 19
	mirror_mesh.cast_shadow = 0

	# Configure the reflection camera.
	mirror_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	mirror_camera.fov = mirror_fov
	mirror_camera.near = 0.05
	mirror_camera.make_current()
	mirror_camera.set_cull_mask_value(20, false)

	# Create the polished mirror shader.
	var shader = Shader.new()

	shader.code = """
	shader_type spatial;
	render_mode fog_disabled;

	uniform sampler2D mirror_texture : source_color, filter_linear, repeat_disable;

	uniform float brightness = 0.75;
	uniform float metallic = 1.0;
	uniform float roughness = 0.025;
	uniform float surface_strength = 0.18;
	uniform float contrast = 1.1;
	uniform vec4 mirror_tint : source_color = vec4(0.96, 0.98, 1.0, 1.0);

	void fragment() {
		vec2 uv = UV;
		uv.x = 1.0 - uv.x;

		// Camera reflection.
		vec3 reflection = texture(mirror_texture, uv).rgb;

		// Increase contrast.
		reflection = max(
			(reflection - vec3(0.18)) * contrast + vec3(0.18),
			vec3(0.0)
		);

		// Subtle silver tint.
		reflection *= mirror_tint.rgb;

		// Fresnel effect at grazing angles.
		float fresnel = pow(
			1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0),
			5.0
		);

		// Polished metallic surface.
		ALBEDO = vec3(surface_strength) * mirror_tint.rgb;

		METALLIC = metallic;
		ROUGHNESS = roughness;
		SPECULAR = 0.5;

		// Slightly stronger reflection at grazing angles.
		EMISSION = reflection * brightness
			* (1.0 + fresnel * 0.12);
	}
	"""

	mirror_material = ShaderMaterial.new()
	mirror_material.shader = shader

	mirror_material.set_shader_parameter(
		"mirror_texture", viewport.get_texture()
	)

	mirror_mesh.material_override = mirror_material

	update_material()


func _process(_delta):
	var player_camera = get_viewport().get_camera_3d()

	if player_camera == null:
		return

	# Get the mirror's orientation.
	var center = mirror_mesh.global_position
	var normal = mirror_mesh.global_transform.basis.z.normalized()
	var right = mirror_mesh.global_transform.basis.x.normalized()
	var up = mirror_mesh.global_transform.basis.y.normalized()

	var offset = player_camera.global_position - center

	# Keep the reflection camera on the player's side.
	if offset.dot(normal) < 0.0:
		normal = -normal

	# Keep the camera in front of the mirror.
	mirror_camera.global_position = center + normal * camera_offset

	# Calculate the fake reflection angles.
	var distance = maxf(absf(offset.dot(normal)), 0.5)

	var horizontal = clampf(
		offset.dot(right) / distance, -1.0, 1.0
	)

	var vertical = clampf(
		offset.dot(up) / distance, -1.0, 1.0
	)

	var direction = (
		normal
		- right * horizontal * movement_strength
		- up * vertical * movement_strength
	).normalized()

	# Rotate without moving behind walls.
	mirror_camera.look_at(
		mirror_camera.global_position + direction,
		up
	)

	# Update camera settings.
	mirror_camera.fov = mirror_fov
	mirror_camera.cull_mask = player_camera.cull_mask
	mirror_camera.set_cull_mask_value(20, false)

	update_material()


func update_material():
	mirror_material.set_shader_parameter("brightness", brightness)
	mirror_material.set_shader_parameter("metallic", metallic)
	mirror_material.set_shader_parameter("roughness", roughness)
	mirror_material.set_shader_parameter("surface_strength", surface_strength)
	mirror_material.set_shader_parameter("contrast", contrast)
	mirror_material.set_shader_parameter("mirror_tint", mirror_tint)
