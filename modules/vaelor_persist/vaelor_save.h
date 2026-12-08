#pragma once

#include "core/object/ref_counted.h"
#include "core/variant/variant.h"

// Versioned, checksummed save slots with atomic writes.
//
// Each slot is a small text file:
//   VAELOR1
//   <sha256 of the JSON body, or '-' when checksums are disabled>
//   <JSON body>
//
// Writes go to "<slot>.tmp" and are renamed into place, so a crash mid-write
// cannot leave a half-written save behind.
class VaelorSave : public RefCounted {
	GDCLASS(VaelorSave, RefCounted);

	String base_dir = "user://saves";
	int slot_count = 4;
	bool checksum_enabled = true;
	Error last_error = OK;

	void _ensure_dir() const;
	bool _valid_slot(int p_slot) const;

protected:
	static void _bind_methods();

public:
	Error save_slot(int p_slot, const Dictionary &p_data);
	Dictionary load_slot(int p_slot);
	bool has_slot(int p_slot) const;
	Error delete_slot(int p_slot);
	Array list_slots() const;
	String slot_path(int p_slot) const;

	void set_base_dir(const String &p_dir);
	String get_base_dir() const;

	void set_slot_count(int p_count);
	int get_slot_count() const;

	void set_checksum_enabled(bool p_enabled);
	bool is_checksum_enabled() const;

	int get_last_error() const;
};
