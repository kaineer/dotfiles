local ctx = import 'ctx.jsonnet';
local F = import 'file-task.jsonnet';

[
  F.Dir(
    ctx.home + '/.grok',
    name='Mkdir for grok config',
    recurse=true,
  ),
  F.Link(
    ctx.files + '/grok/config.toml',
    ctx.home + '/.grok/config.toml',
    name='Link grok config',
    mode='644',
  ),
]
