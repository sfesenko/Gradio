test_deps = [
  dependency('gio-2.0', version: '>= 2.76'),
]

test_update = executable('test_update',
  'test_update.vala',
  'test_cast_update.vala',
  'test_library_update.vala',
  'test_player_update.vala',
  'test_shell_update.vala',
  'test_search_update.vala',
  'update_fixtures.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('update-model', test_update)

test_elmish = executable('test_elmish',
  'test_elmish.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('test elmish core', test_elmish)

test_radio_station = executable('test_radio_station',
  'test_radio_station.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('radio-station', test_radio_station)

test_app_config = executable('test_app_config',
  'test_app_config.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('app-config', test_app_config)

test_app_model = executable('test_app_model',
  'test_app_model.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('app-model', test_app_model)

test_cast_state = executable('test_cast_state',
  'test_cast_state.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('cast-state', test_cast_state)

test_search_state = executable('test_search_state',
  'test_search_state.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('search-state', test_search_state)

test_library_state = executable('test_library_state',
  'test_library_state.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('library-state', test_library_state)

test_player_state = executable('test_player_state',
  'test_player_state.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('player-state', test_player_state)

test_http = executable('test_http',
  'test_http.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('http', test_http)

test_radio_browser = executable('test_radio_browser',
  'test_radio_browser.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('radio-browser', test_radio_browser)

test_player = executable('test_player',
  'test_player.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('player', test_player)

test_app_runtime = executable('test_app_runtime',
  'test_app_runtime.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('app-runtime', test_app_runtime)

test_file_io = executable('test_file_io',
  'test_file_io.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('file-io', test_file_io)

test_favicon = executable('test_favicon',
  'test_favicon.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('favicon', test_favicon)

test_station_sort = executable('test_station_sort',
  'test_station_sort.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('station-sort', test_station_sort)

test_station_transfer = executable('test_station_transfer',
  'test_station_transfer.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('station-transfer', test_station_transfer)

test_mpris = executable('test_mpris',
  'test_mpris.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('mpris', test_mpris)

test_search_provider = executable('test_search_provider',
  'test_search_provider.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('search-provider', test_search_provider)

test_station_validation = executable('test_station_validation',
  'test_station_validation.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('station-validation', test_station_validation)

test_station_list_state = executable('test_station_list_state',
  'test_station_list_state.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('station-list-state', test_station_list_state)

test_cast = executable('test_cast',
  'test_cast.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('cast', test_cast)

test_cast_metadata = executable('test_cast_metadata',
  'test_cast_metadata.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('cast-metadata', test_cast_metadata)

test_json_util = executable('test_json_util',
  'test_json_util.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('json-util', test_json_util)

test_url_util = executable('test_url_util',
  'test_url_util.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('url-util', test_url_util)

test_cast_util = executable('test_cast_util',
  'test_cast_util.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('cast-util', test_cast_util)

test_log = executable('test_log',
  'test_log.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('log', test_log)

test_cast_mdns = executable('test_cast_mdns',
  'test_mdns.vala',
  dependencies: [test_deps, lib_core_dep],
)
test('cast-mdns', test_cast_mdns)

# Every source file with translatable strings must be in po/POTFILES.in,
# otherwise its strings silently never reach translators.
test('i18n-potfiles',
  find_program('sh'),
  args: [files('../po/check-pot.sh'), '--coverage'],
)

# src/cast/ must not fall back to the Gradio JSON helpers.
test('cast-boundary',
  find_program('sh'),
  args: [files('check-cast-boundary.sh')],
)
