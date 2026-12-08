#pragma once

#include "core/io/config_file.h"
#include "core/object/ref_counted.h"
#include "core/variant/variant.h"

// Small typed settings store on top of ConfigFile, with lazy loading so it can
// be created before the user data directory is known to be writable.
class VaelorSettings : public RefCounted {
	GDCLASS(VaelorSettings, RefCounted);

	String path = "user://vaelor_settings.cfg";
	Ref<ConfigFile> config;
	bool loaded = false;

	void _ensure_loaded();

protected:
	static void _bind_methods();

public:
	VaelorSettings();

	Error load();
	Error save();

	void set_value(const String &p_section, const String &p_key, const Variant &p_value);
	Variant get_value(const String &p_section, const String &p_key, const Variant &p_default = Variant());
	bool has_value(const String &p_section, const String &p_key);
	PackedStringArray get_sections();

	void set_path(const String &p_path);
	String get_path() const;
};
