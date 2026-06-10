package main

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import "core:time"

ALLOWED_EXTENSION :: []string{".png", ".jpg", ".jpeg", ".mov"}

archive_file :: proc(dir, dest_dir, filename: string) -> bool {
	old_path, _ := filepath.join([]string{dir, filename})
	defer delete(old_path)

	new_path, _ := filepath.join([]string{dest_dir, filename})
	defer delete(new_path)

	err := os.rename(old_path, new_path)
	if err != nil {
		fmt.eprintfln("failed to backup file: %s, %v", filename, err)
		return false
	}

	fmt.printfln("done archive: %s", new_path)
	return true
}

main :: proc() {
	dir := "/Users/kevintung/desktop"

	entries, err := os.read_directory_by_path(dir, 0, context.allocator)
	if err != nil {
		fmt.printfln("failed to read directory: %s: %v", dir, err)
		return
	}
	defer os.file_info_slice_delete(entries, context.allocator)

	files_to_backup := make([dynamic]string)
	defer delete(files_to_backup)
	for entry in entries {
		if entry.type == .Regular {
			ext := strings.to_lower(os.ext(entry.fullpath), context.temp_allocator)

			if slice.contains(ALLOWED_EXTENSION, ext) {
				append(&files_to_backup, entry.name)
			}
		}
	}

	// create a current date directory and store stuff in
	dest := "/Users/kevintung/backup_screenshots"
	now := time.now()
	year, month, day := time.date(now)
	dir_name := fmt.aprintf("%04d%02d%02d", year, int(month), day)
	defer delete(dir_name)

	path, _ := filepath.join([]string{dest, dir_name})
	defer delete(path)

	if !os.is_directory(path) {
		err := os.make_directory_all(path)
		if err != nil {
			fmt.printfln("error making directory: %s, %v", path, err)
			return
		}
	}

	// backup stuff into directory
	for filename in files_to_backup {
		archive_file(dir, path, filename)
	}
}
