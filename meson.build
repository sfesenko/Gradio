project('gradio', ['c', 'vala'],
          version: '8.0.0',
    meson_version: '>= 0.59.0',
  default_options: [ 'warning_level=2',
                     'werror=false',
                   ],
)

i18n = import('i18n')

gnome = import('gnome')

add_global_arguments([
        '-DGETTEXT_PACKAGE="@0@"'.format(meson.project_name()),
    ],
    language: 'c'
)


subdir('data')
subdir('po')

gnome.post_install(
  gtk_update_icon_cache: true,
  update_desktop_database: true,
)


# Shared library for pure logic (testable without GTK).
# Everything in here must stay GTK-free: no widgets, no Gtk imports.
# --- Cast support (Google Cast v2) ---
lib_core_c_args = ['-DHAVE_CAST=1', '-DG_LOG_DOMAIN="gradio"']

lib_core_sources = [
  'src/log.vala',
  'src/elmish.vala',
  'src/model/messages.vala',
  'src/model/library-messages.vala',
  'src/model/player-messages.vala',
  'src/model/cast-messages.vala',
  'src/model/shell-messages.vala',
  'src/model/search-messages.vala',
  'src/model/app-model.vala',
  'src/model/library-state.vala',
  'src/model/player-state.vala',
  'src/model/cast-state.vala',
  'src/model/search-state.vala',
  'src/commands.vala',
  'src/app-runtime.vala',
  'src/model/radio-station.vala',
  'src/model/app-config.vala',
  'src/model/playback-lifecycle.vala',
  'src/model/station-sort.vala',
  'src/model/station-list-state.vala',
  'src/model/search-filters.vala',
  'src/model/station-validation.vala',
  'src/model/station-transfer.vala',
  'src/model/json-util.vala',
  'src/model/url-util.vala',
  'src/model/locale.vala',
  'src/backend/http.vala',
  'src/backend/file-io.vala',
  'src/backend/config-store.vala',
  'src/backend/task.vala',
  'src/backend/radio-browser.vala',
  'src/backend/player.vala',
  'src/backend/favicon.vala',
  'src/backend/mpris.vala',
  'src/backend/sleep-inhibitor.vala',
  'src/backend/search-provider.vala',
  'src/app-update.vala',
  'src/update/library-update.vala',
  'src/update/player-update.vala',
  'src/update/cast-update.vala',
  'src/update/shell-update.vala',
  'src/update/search-update.vala',
  'src/cast/cast-service.vala',
  'src/cast/mdns.vala',
  'src/cast/cast-connection.vala',
  'src/cast/cast-device.vala',
  'src/cast/cast-metadata-poller.vala',
  'src/cast/cast-util.vala',
]

lib_core_deps = [
  dependency('gio-2.0', version: '>= 2.76'),
  dependency('json-glib-1.0'),
  dependency('libsoup-3.0'),
  dependency('gstreamer-1.0'),
  dependency('gstreamer-pbutils-1.0'),
  dependency('gdk-pixbuf-2.0'),
]

lib_core = static_library('gradio-core',
  lib_core_sources,
  'src/cast/cast-proto.c',
  'src/log-writer.c',
  c_args: lib_core_c_args,
  include_directories: include_directories('.', 'src'),
  dependencies: lib_core_deps,
)

lib_core_dep = declare_dependency(
  link_with: lib_core,
  include_directories: include_directories('.'),
  dependencies: lib_core_deps,
)


config_data = configuration_data()
config_data.set_quoted('LOCALEDIR', join_paths(get_option('prefix'), get_option('localedir')))
config_data.set_quoted('GETTEXT_PACKAGE', meson.project_name())
config_data.set_quoted('VERSION', meson.project_version())
config_file = configure_file(
    input: 'src/Config.vala.in',
    output: '@BASENAME@',
    configuration: config_data
)

executable(
  meson.project_name(),
  [
    'src/main.vala',
    'src/app-view.vala',
    'src/view/station-row.vala',
    'src/view/station-list.vala',
    'src/view/library-page.vala',
    'src/view/add-station-page.vala',
    'src/view/cast-button.vala',
    'src/view/station-editor-dialog.vala',
    'src/view/details-panel.vala',
    'src/view/player-bar.vala',
    'src/view/settings-dialog.vala',
    config_file,
  ],
  vala_args: [ '--target-glib=2.76' ],
  c_args: ['-DG_LOG_DOMAIN="gradio"'],
  dependencies: [
    dependency('gtk4', version: '>= 4.12'),
    lib_core_dep,
  ],
  install: true,
)

subdir('tests')
