#include "vaelor_save.h"

#include "core/config/project_settings.h"
#include "core/io/dir_access.h"
#include "core/io/file_access.h"
#include "core/io/json.h"
#include "core/object/class_db.h"

static const char *VAELOR_SAVE_MAGIC = "VAELOR1";

bool VaelorSave::_valid_slot(int p_slot) const {
	return p_slot >= 0 && p_slot < slot_count;
}

void VaelorSave::_ensure_dir() const {
	const String abs = ProjectSettings::get_singleton()->globalize_path(base_dir);
	DirAccess::make_dir_recursive_absolute(abs);
}

String VaelorSave::slot_path(int p_slot) const {
	return base_dir.path_join(vformat("slot_%02d.vsave", p_slot));
}

Error VaelorSave::save_slot(int p_slot, const Dictionary &p_data) {
	if (!_valid_slot(p_slot)) {
		last_error = ERR_INVALID_PARAMETER;
		return last_error;
	}

	_ensure_dir();

	const String path = slot_path(p_slot);
	const String tmp_path = path + ".tmp";
	const String json = JSON::stringify(p_data, "\t", false);

	String payload = String(VAELOR_SAVE_MAGIC) + "\n";
	payload += checksum_enabled ? json.sha256_text() : String("-");
	payload += "\n";
	payload += json;

	Ref<FileAccess> f = FileAccess::open(tmp_path, FileAccess::WRITE);
	if (f.is_null()) {
		last_error = ERR_FILE_CANT_WRITE;
		return last_error;
	}
	f->store_string(payload);
	f->close();

	const String abs_tmp = ProjectSettings::get_singleton()->globalize_path(tmp_path);
	const String abs_path = ProjectSettings::get_singleton()->globalize_path(path);

	// The rename is the commit point: either the old save or the new one exists.
	DirAccess::remove_absolute(abs_path);
	last_error = DirAccess::rename_absolute(abs_tmp, abs_path);
	return last_error;
}

Dictionary VaelorSave::load_slot(int p_slot) {
	Dictionary out;

	if (!_valid_slot(p_slot)) {
		last_error = ERR_INVALID_PARAMETER;
		return out;
	}

	const String path = slot_path(p_slot);
	if (!FileAccess::exists(path)) {
		last_error = ERR_FILE_NOT_FOUND;
		return out;
	}

	const String text = FileAccess::get_file_as_string(path);
	const int nl1 = text.find("\n");
	if (nl1 == -1) {
		last_error = ERR_FILE_CORRUPT;
		return out;
	}
	if (text.substr(0, nl1) != String(VAELOR_SAVE_MAGIC)) {
		last_error = ERR_FILE_UNRECOGNIZED;
		return out;
	}

	const int nl2 = text.find("\n", nl1 + 1);
	if (nl2 == -1) {
		last_error = ERR_FILE_CORRUPT;
		return out;
	}

	const String hash = text.substr(nl1 + 1, nl2 - nl1 - 1);
	const String json = text.substr(nl2 + 1);

	if (checksum_enabled && hash != "-" && hash != json.sha256_text()) {
		last_error = ERR_FILE_CORRUPT;
		return out;
	}

	const Variant parsed = JSON::parse_string(json);
	if (parsed.get_type() != Variant::DICTIONARY) {
		last_error = ERR_PARSE_ERROR;
		return out;
	}

	last_error = OK;
	out = parsed;
	return out;
}

bool VaelorSave::has_slot(int p_slot) const {
	return _valid_slot(p_slot) && FileAccess::exists(slot_path(p_slot));
}

Error VaelorSave::delete_slot(int p_slot) {
	if (!_valid_slot(p_slot)) {
		last_error = ERR_INVALID_PARAMETER;
		return last_error;
	}
	if (!FileAccess::exists(slot_path(p_slot))) {
		last_error = ERR_FILE_NOT_FOUND;
		return last_error;
	}
	const String abs = ProjectSettings::get_singleton()->globalize_path(slot_path(p_slot));
	last_error = DirAccess::remove_absolute(abs);
	return last_error;
}

Array VaelorSave::list_slots() const {
	Array slots;
	for (int i = 0; i < slot_count; i++) {
		if (FileAccess::exists(slot_path(i))) {
			slots.push_back(i);
		}
	}
	return slots;
}

void VaelorSave::set_base_dir(const String &p_dir) {
	base_dir = p_dir;
}

String VaelorSave::get_base_dir() const {
	return base_dir;
}

void VaelorSave::set_slot_count(int p_count) {
	slot_count = MAX(1, p_count);
}

int VaelorSave::get_slot_count() const {
	return slot_count;
}

void VaelorSave::set_checksum_enabled(bool p_enabled) {
	checksum_enabled = p_enabled;
}

bool VaelorSave::is_checksum_enabled() const {
	return checksum_enabled;
}

int VaelorSave::get_last_error() const {
	return (int)last_error;
}

void VaelorSave::_bind_methods() {
	ClassDB::bind_method(D_METHOD("save_slot", "slot", "data"), &VaelorSave::save_slot);
	ClassDB::bind_method(D_METHOD("load_slot", "slot"), &VaelorSave::load_slot);
	ClassDB::bind_method(D_METHOD("has_slot", "slot"), &VaelorSave::has_slot);
	ClassDB::bind_method(D_METHOD("delete_slot", "slot"), &VaelorSave::delete_slot);
	ClassDB::bind_method(D_METHOD("list_slots"), &VaelorSave::list_slots);
	ClassDB::bind_method(D_METHOD("slot_path", "slot"), &VaelorSave::slot_path);
	ClassDB::bind_method(D_METHOD("get_last_error"), &VaelorSave::get_last_error);

	ClassDB::bind_method(D_METHOD("set_base_dir", "dir"), &VaelorSave::set_base_dir);
	ClassDB::bind_method(D_METHOD("get_base_dir"), &VaelorSave::get_base_dir);
	ADD_PROPERTY(PropertyInfo(Variant::STRING, "base_dir"), "set_base_dir", "get_base_dir");

	ClassDB::bind_method(D_METHOD("set_slot_count", "count"), &VaelorSave::set_slot_count);
	ClassDB::bind_method(D_METHOD("get_slot_count"), &VaelorSave::get_slot_count);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "slot_count"), "set_slot_count", "get_slot_count");

	ClassDB::bind_method(D_METHOD("set_checksum_enabled", "enabled"), &VaelorSave::set_checksum_enabled);
	ClassDB::bind_method(D_METHOD("is_checksum_enabled"), &VaelorSave::is_checksum_enabled);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "checksum_enabled"), "set_checksum_enabled", "is_checksum_enabled");
}
