
extends Node3D

@onready var mirror_mesh = $MeshInstance3D
@onready var viewport = $SubViewport
@onready var mirror_camera = $SubViewport/Camera3D

func _ready():
	# Prevent the mirror from reflecting itself.
	mirror_mesh.layers = 1 << 19
	mirror_mesh.cast_shadow = 0

	# Create the mirror shader.
	var shader = Shader.new()
	shader.code = """
	shader_type spatial;
	render_mode unshaded;

	uniform sampler2D mirror_texture : filter_linear, repeat_disable;

	void fragment() {
		vec2 uv = SCREEN_UV;
		uv.x = 1.0 - uv.x;
		ALBEDO = texture(mirror_texture, uv).rgb;
	}
	"""

	var material = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("mirror_texture", viewport.get_texture())
	mirror_mesh.material_override = material

	mirror_camera.make_current()


func _process(_delta):
	var player_camera = get_viewport().get_camera_3d()

	if player_camera == null:
		return

	# Match the player's camera.
	viewport.size = Vector2i(get_viewport().get_visible_rect().size)
	mirror_camera.fov = player_camera.fov
	mirror_camera.keep_aspect = player_camera.keep_aspect
	mirror_camera.cull_mask = player_camera.cull_mask
	mirror_camera.set_cull_mask_value(20, false)

	# Calculate the mirror plane.
	var normal = global_transform.basis.z.normalized()
	var offset = player_camera.global_position - global_position

	# Reflect the camera position.
	var reflected_position = player_camera.global_position \
		- 2.0 * offset.dot(normal) * normal

	# Reflect the camera rotation.
	var basis = player_camera.global_transform.basis

	var x = -reflect_vector(basis.x, normal)
	var y = reflect_vector(basis.y, normal)
	var z = reflect_vector(basis.z, normal)

	mirror_camera.global_transform = Transform3D(
		Basis(x, y, z).orthonormalized(),
		reflected_position
	)


func reflect_vector(vector: Vector3, normal: Vector3) -> Vector3:
	return vector - 2.0 * vector.dot(normal) * normal
