"""Public API for addlicense rules."""

load(":impl.bzl", _addlicense_fix = "addlicense_fix", _addlicense_check = "addlicense_check")

addlicense_fix = _addlicense_fix
addlicense_check = _addlicense_check
