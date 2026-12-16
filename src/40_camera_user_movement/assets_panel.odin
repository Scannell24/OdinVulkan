package main

import "core:fmt"
import "core:os"
import "core:strings"

import im "../../libs/imgui"

ASSETS_ROOT :: "../../assets"

Asset_Browser :: struct {
	relative_path: string,
	entries:       []os.File_Info,
	selected:      int,
	loaded:        bool,
	err:           os.Error,
}

assets_panel_height :: proc() -> f32 {
	return min(f32(240), im.GetMainViewport().WorkSize.y * 0.4)
}

destroy_asset_browser :: proc(browser: ^Asset_Browser) {
	os.file_info_slice_delete(browser.entries, context.allocator)
	delete(browser.relative_path)
	browser^ = {}
}

// Cache directory listings until navigation or Refresh, rather than accessing
// the filesystem every frame. Only folders below the assets root are offered.
asset_browser_navigate :: proc(browser: ^Asset_Browser, relative_path: string) {
	next_path := strings.clone(relative_path)
	destroy_asset_browser(browser)
	browser.relative_path = next_path
	browser.selected = -1
	browser.loaded = true
	path := fmt.aprintf("%s/%s", ASSETS_ROOT, browser.relative_path)
	defer delete(path)
	browser.entries, browser.err = os.read_all_directory_by_path(path, context.allocator)
}

render_assets_panel :: proc(app: ^App) {
	browser := &app.asset_browser
	if !browser.loaded {
		asset_browser_navigate(browser, "")
	}
	viewport := im.GetMainViewport()
	height := assets_panel_height()
	im.SetNextWindowPos({viewport.WorkPos.x, viewport.WorkPos.y + viewport.WorkSize.y - height}, .Always)
	im.SetNextWindowSize({viewport.WorkSize.x, height}, .Always)
	if !im.Begin("Assets", &app.show_assets, {.NoMove, .NoResize, .NoCollapse}) {
		im.End()
		return
	}

	if im.Button("Assets root") {
		asset_browser_navigate(browser, "")
	}
	im.SameLine()
	if im.Button("Up") && len(browser.relative_path) > 0 {
		last_slash := strings.last_index(browser.relative_path, "/")
		parent := browser.relative_path[:max(0, last_slash)]
		asset_browser_navigate(browser, parent)
	}
	im.SameLine()
	if im.Button("Refresh") {
		asset_browser_navigate(browser, browser.relative_path)
	}
	im.SameLine()
	im.Text("assets/%s", browser.relative_path)
	im.Separator()

	if browser.err != nil {
		message := fmt.caprintf("Cannot read this folder: %v", browser.err)
		im.TextWrapped("%s", message)
		delete(message)
	} else {
		// The list and inspector scroll independently in the fixed bottom panel.
		if im.BeginChild("Asset list", {viewport.WorkSize.x * 0.55, 0}) {
			if len(browser.entries) == 0 {
				im.TextDisabled("This folder is empty.")
			}
			navigate_to := -1
			// Show directories first, then files.
			for directories in ([2]bool{true, false}) {
				for entry, index in browser.entries {
					is_directory := entry.type == .Directory
					if is_directory != directories {
						continue
					}
					prefix := "[Folder]" if is_directory else "[File]"
					label := fmt.caprintf("%s %s###asset_%d", prefix, entry.name, index)
					if im.Selectable(label, browser.selected == index) {
						if is_directory {
							navigate_to = index
						} else {
							browser.selected = index
						}
					}
					delete(label)
				}
			}
			// Navigate after iterating so no entry references outlive the listing.
			if navigate_to >= 0 {
				relative_path := fmt.aprintf("%s%s%s", browser.relative_path,
				                            "/" if len(browser.relative_path) > 0 else "",
				                            browser.entries[navigate_to].name)
				asset_browser_navigate(browser, relative_path)
				delete(relative_path)
			}
		}
		im.EndChild()
		im.SameLine()
		if im.BeginChild("Asset details", {0, 0}) {
			if browser.selected >= 0 && browser.selected < len(browser.entries) {
				entry := browser.entries[browser.selected]
				im.TextWrapped("%s", entry.name)
				im.Text("Size: %lld bytes", entry.size)
				im.TextWrapped("Path: assets/%s%s%s", browser.relative_path,
				               "/" if len(browser.relative_path) > 0 else "", entry.name)
			} else {
				im.TextWrapped("Click a folder to browse it. Select a file to inspect its details.")
			}
		}
		im.EndChild()
	}
	im.End()
}
