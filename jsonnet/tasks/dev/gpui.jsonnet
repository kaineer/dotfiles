local S = import 'split.jsonnet';

// Linux build deps from GPUI docs (Debian package names).
local gpui_packages = [
  'build-essential',
  'pkg-config',
  'libfontconfig-dev',
  'libwayland-dev',
  'libxkbcommon-dev',
  'libxcb1-dev',
  'libxkbcommon-x11-dev',
  'libvulkan1',
];

S.System([
  {
    name: 'Install gpui development packages',
    package: {
      name: gpui_packages,
      state: 'present',
    },
  },
])
