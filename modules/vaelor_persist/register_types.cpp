#include "register_types.h"

#include "core/object/class_db.h"
#include "vaelor_save.h"
#include "vaelor_settings.h"

void initialize_vaelor_persist_module(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}

	GDREGISTER_CLASS(VaelorSave);
	GDREGISTER_CLASS(VaelorSettings);
}

void uninitialize_vaelor_persist_module(ModuleInitializationLevel p_level) {
	if (p_level != MODULE_INITIALIZATION_LEVEL_SCENE) {
		return;
	}
}
