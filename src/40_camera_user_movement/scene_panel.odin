package main

import im "../../libs/imgui"
import ovk "../../libs/ovk"
import "core:math"

Scene_Selection :: enum {
	Mesh,
	Camera,
}

// This example draws one mesh. Read its statistics from the same GPU buffers
// used for rendering, and camera values directly from the active camera.
render_scene_panel :: proc(app: ^App) {
	viewport := im.GetMainViewport()
	panel_width := min(f32(300), viewport.WorkSize.x)
	im.SetNextWindowPos({viewport.WorkPos.x + viewport.WorkSize.x - panel_width, viewport.WorkPos.y}, .Always)
	panel_height := viewport.WorkSize.y
	if app.show_assets {
		panel_height -= assets_panel_height()
	}
	im.SetNextWindowSize({panel_width, panel_height}, .Always)
	if !im.Begin("Scene objects", &app.show_scene, {.NoMove, .NoResize, .NoCollapse}) {
		im.End()
		return
	}

	im.TextDisabled("1 mesh, 1 camera")
	im.Separator()
	if im.Selectable("Viking Room (mesh)", app.scene_selection == .Mesh) {
		app.scene_selection = .Mesh
	}
	if im.Selectable("Camera (active)", app.scene_selection == .Camera) {
		app.scene_selection = .Camera
	}
	im.Separator()

	switch app.scene_selection {
	case .Mesh:
		im.Text("Viking Room")
		im.TextWrapped("Source: assets/models/viking_room/viking_room.obj")
		im.Text("Vertices: %llu", app.vertex_buffer.size / size_of(ovk.Vertex))
		im.Text("Indices: %llu", app.index_buffer.size / size_of(u32))
		im.Text("Triangles: %llu", app.index_buffer.size / size_of(u32) / 3)
		im.Separator()
		im.Text("Position: 0, 0, 0")
		im.Text("Rotation X: -90 degrees")
		im.Text("Scale: 1, 1, 1")
		im.TextWrapped("The model rotation converts the asset from Z-up to world Y-up.")
	case .Camera:
		im.Text("Active camera")
		im.Text("World position")
		im.Text("X: %.3f", app.camera.position.x)
		im.Text("Y: %.3f", app.camera.position.y)
		im.Text("Z: %.3f", app.camera.position.z)
		im.Separator()
		im.Text("Yaw: %.1f degrees", math.to_degrees(app.camera.yaw))
		im.Text("Pitch: %.1f degrees", math.to_degrees(app.camera.pitch))
		im.Text("Vertical FOV: 45 degrees")
		im.Text("Clip range: 0.1 - 10")
		if app.camera_control_enabled {
			im.TextWrapped("Camera control active. Press Escape to release the cursor.")
		} else {
			if im.Button("Enable camera control") {
				toggle_camera_control(app)
			}
		}
	}
	im.End()
}
