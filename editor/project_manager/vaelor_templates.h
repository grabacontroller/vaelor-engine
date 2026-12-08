#pragma once

#include "core/string/ustring.h"
#include "core/variant/array.h"

namespace VaelorTemplates {

// Directory containing the template folders, or an empty string if none found.
String get_root();

// Each entry: { "dir": String, "name": String, "description": String }.
Array get_templates();

// Copies a template into p_to, skipping files the project creation flow
// generates itself (project.godot, icon.svg, template.cfg, .godot cache).
Error copy_to(const String &p_from, const String &p_to);

} // namespace VaelorTemplates
