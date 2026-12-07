package grc.s3.public_access

import rego.v1

required_settings := {
	"block_public_acls",
	"block_public_policy",
	"ignore_public_acls",
	"restrict_public_buckets",
}

# Require the boolean true, including when a key or the whole input is missing.
deny contains sprintf("%s must be present and boolean true", [setting]) if {
	some setting in required_settings
	not input[setting] == true
}

default allow := false

allow if {
	count(deny) == 0
}
