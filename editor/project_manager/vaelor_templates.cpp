#include "vaelor_templates.h"

#include "core/error/error_list.h"
#include "core/io/config_file.h"
#include "core/io/dir_access.h"
#include "core/io/file_access.h"
#include "core/os/os.h"
#include "core/templates/vector.h"
#include "core/variant/dictionary.h"

namespace {

Error _copy_tree(const String &p_from, const String &p_to) {
	Error err = DirAccess::make_dir_recursive_absolute(p_to);
	if (err != OK && err != ERR_ALREADY_EXISTS) {
		return err;
	}

	Ref<DirAccess> da = DirAccess::open(p_from);
	if (da.is_null()) {
		return ERR_CANT_OPEN;
	}

	Error result = OK;
	da->list_dir_begin();
	for (String f = da->get_next(); !f.is_empty(); f = da->get_next()) {
		if (f == "." || f == ".." || f == ".godot") {
			continue;
		}
		// Files the project creation flow writes itself, or template metadata.
		if (f == "project.godot" || f == "icon.svg" || f == "icon.svg.import" ||
				f == "template.cfg" || f == ".editorconfig") {
			continue;
		}

		const String src = p_from.path_join(f);
		const String dst = p_to.path_join(f);
		if (da->current_is_dir()) {
			result = _copy_tree(src, dst);
		} else {
			result = DirAccess::copy_absolute(src, dst);
		}
		if (result != OK) {
			break;
		}
	}
	da->list_dir_end();
	return result;
}

} // namespace

String VaelorTemplates::get_root() {
	const String exe_dir = OS::get_singleton()->get_executable_path().get_base_dir();
	const String candidates[3] = {
		exe_dir.path_join("templates"),
		exe_dir.path_join("..").path_join("templates"),
		exe_dir.path_join("..").path_join("..").path_join("templates"),
	};
	for (int i = 0; i < 3; i++) {
		if (DirAccess::dir_exists_absolute(candidates[i])) {
			return candidates[i].simplify_path();
		}
	}
	return String();
}

Array VaelorTemplates::get_templates() {
	Array out;

	const String root = get_root();
	if (root.is_empty()) {
		return out;
	}

	Ref<DirAccess> da = DirAccess::open(root);
	if (da.is_null()) {
		return out;
	}

	Vector<String> names;
	da->list_dir_begin();
	for (String f = da->get_next(); !f.is_empty(); f = da->get_next()) {
		if (f.begins_with(".") || !da->current_is_dir()) {
			continue;
		}
		if (!FileAccess::exists(root.path_join(f).path_join("project.godot"))) {
			continue;
		}
		names.push_back(f);
	}
	da->list_dir_end();
	names.sort();

	for (int i = 0; i < names.size(); i++) {
		const String dir = root.path_join(names[i]);
		Dictionary entry;
		entry["dir"] = dir;

		String display = names[i].capitalize();
		String description;
		Ref<ConfigFile> cfg;
		cfg.instantiate();
		if (cfg->load(dir.path_join("template.cfg")) == OK) {
			display = cfg->get_value("template", "name", display);
			description = cfg->get_value("template", "description", description);
		}
		entry["name"] = display;
		entry["description"] = description;
		out.push_back(entry);
	}

	return out;
}

Error VaelorTemplates::copy_to(const String &p_from, const String &p_to) {
	if (p_from.is_empty() || p_to.is_empty()) {
		return ERR_INVALID_PARAMETER;
	}
	return _copy_tree(p_from, p_to);
}
