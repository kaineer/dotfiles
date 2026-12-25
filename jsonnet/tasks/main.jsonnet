// Top-level task assembly: one main.jsonnet per area → {system, user}.
local S = import 'split.jsonnet';
local dev = import 'dev/main.jsonnet';
local cli = import 'cli/main.jsonnet';
local rust = import 'rust/main.jsonnet';
local media = import 'media/main.jsonnet';
local desktop = import 'desktop/main.jsonnet';

S.Merge([dev, cli, rust, media, desktop])
