// Development toolchain: system libs + rustup + cli-rs checkout.
// Runs before cli/ so cargo installs (yazi, …) see rustup.
local S = import 'split.jsonnet';
local gpui = import 'gpui.jsonnet';
local rustup = import 'rustup.jsonnet';
local cliRs = import 'cli-rs.jsonnet';

S.Merge([gpui, rustup, cliRs])
