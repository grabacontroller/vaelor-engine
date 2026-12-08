#include "vaelor_settings.h"

#include "core/io/file_access.h"
#include "core/object/class_db.h"

VaelorSettings::VaelorSettings() {
	config.instantiate();
}

void VaelorSettings::_ensure_loaded() {
	if (loaded) {
		return;
	}
	loaded = true;
	if (FileAccess::exists(path)) {
		config->load(path);
	}
}

Error VaelorSettings::load() {
	loaded = true;
	config = Ref<ConfigFile>();
	config.instantiate();
	if (!FileAccess::exists(path)) {
		return OK;
	}
	return config->load(path);
}

Error VaelorSettings::save() {
	_ensure_loaded();
	return config->save(path);
}

void VaelorSettings::set_value(const String &p_section, const String &p_key, const Variant &p_value) {
	_ensure_loaded();
	config->set_value(p_section, p_key, p_value);
}

Variant VaelorSettings::get_value(const String &p_section, const String &p_key, const Variant &p_default) {
	_ensure_loaded();
	return config->get_value(p_section, p_key, p_default);
}

bool VaelorSettings::has_value(const String &p_section, const String &p_key) {
	_ensure_loaded();
	return config->has_section_key(p_section, p_key);
}

PackedStringArray VaelorSettings::get_sections() {
	_ensure_loaded();
	return config->get_sections();
}

void VaelorSettings::set_path(const String &p_path) {
	if (path == p_path) {
		return;
	}
	path = p_path;
	loaded = false;
	config = Ref<ConfigFile>();
	config.instantiate();
}

String VaelorSettings::get_path() const {
	return path;
}

void VaelorSettings::_bind_methods() {
	ClassDB::bind_method(D_METHOD("load"), &VaelorSettings::load);
	ClassDB::bind_method(D_METHOD("save"), &VaelorSettings::save);
	ClassDB::bind_method(D_METHOD("set_value", "section", "key", "value"), &VaelorSettings::set_value);
	ClassDB::bind_method(D_METHOD("get_value", "section", "key", "default"), &VaelorSettings::get_value, DEFVAL(Variant()));
	ClassDB::bind_method(D_METHOD("has_value", "section", "key"), &VaelorSettings::has_value);
	ClassDB::bind_method(D_METHOD("get_sections"), &VaelorSettings::get_sections);

	ClassDB::bind_method(D_METHOD("set_path", "path"), &VaelorSettings::set_path);
	ClassDB::bind_method(D_METHOD("get_path"), &VaelorSettings::get_path);
	ADD_PROPERTY(PropertyInfo(Variant::STRING, "path"), "set_path", "get_path");
}
