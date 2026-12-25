// Rust CLI installs from cli-rs.
// rustup and the cli-rs checkout live in dev/; this runs after cli/main.
local S = import 'split.jsonnet';
local cli = import 'cli.jsonnet';

S.Merge([cli])
