package grc.s3.public_access

import rego.v1

secure_settings := {
    "block_public_acls": true,
    "ignore_public_acls": true,
    "block_public_policy": true,
    "restrict_public_buckets": true,
}

test_all_four_enabled if {
    allow with input as secure_settings
}

test_one_setting_disabled if {
    settings := object.union(secure_settings, {"block_public_acls": false})
    not allow with input as settings
}

test_one_setting_missing if {
    settings := object.remove(secure_settings, {"block_public_acls"})
    not allow with input as settings
}
