project('joy', ['vala', 'c'], version: '1.0.0', meson_version: '>=0.61')
executable('joy', ['Joy.vala', 'NoteStore.vala'],
  dependencies: [
    dependency('gtk4', version: '>=4.12'),
    dependency('sqlite3', version: '>=3.24'),
  ])
