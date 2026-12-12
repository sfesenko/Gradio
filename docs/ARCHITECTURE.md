# Half-Elmish Architecture (GTK4 + Vala)

Half-elmish is an Elm-style update loop with an imperative view. Everything
except the view — model, messages, update, commands, subscriptions — is full
elmish; the view mutates GTK widgets directly.

## The loop

```
                ┌─────────────────────────────────────────────┐
                │                                             │
  widget signal │                                             │ return Cmd? (side effects)
       │        ▼                                             ▼
   dispatch(msg) ──► updateModel(msg, model, commands)   Cmd.exec(dispatch, cmd)
                     (pure: model + cmd only)                  │
                       │                                       │  async IO may
                       │ model updated                         │  dispatch back
                       ▼                                       │
               queue view update (coalesced, idle)  ◄──────────┘
                       │
                       ▼
               updateView(msg, model, view)
               (imperative widget mutation)
```

| Piece | File | Pure? |
|---|---|---|
| `Message` | `src/model/messages.vala`, `src/model/*-messages.vala` | yes |
| `AppModel` + nested state | `src/model/app-model.vala`, `src/model/*-state.vala` | yes |
| `updateModel` | `src/app-update.vala`, `src/update/*-update.vala` | yes |
| `Commands` (command factory) | `src/commands.vala` | yes |
| `ElmishProgram`, `Cmd`, `Sub` | `src/elmish.vala` | yes |
| `AppRuntime` (IO implementation) | `src/app-runtime.vala` | no (IO) |
| HTTP, radio-browser, player, favicons, MPRIS | `src/backend/` | no (IO) |
| mDNS, Cast connection and service | `src/cast/` | no (IO) |
| `MainView` and view components | `src/app-view.vala`, `src/view/` | no (widgets) |

Models (stations, config, sorting, transfer) live in `src/model/`. Everything
except `src/app-view.vala`, `src/view/`, and `src/main.vala` is compiled into
`lib_core` (see `meson.build`); the core has no GTK imports, so the glib tests
in `tests/` run headless via `meson test -C builddir`, and backend tests link
libsoup and GStreamer but still need no display.

## Gradio state and IO

`AppModel` holds view state (`LIBRARY`/`ADD_STATION`), `AppConfig` (settings +
stations), current station, playback state, stream metadata, and details
selection. Closely coupled state is grouped into small objects where the group
enforces an invariant: `model.cast` (`CastState`), `model.search`
(`SearchState`), `model.discover` (`DiscoverState`), `model.library`
(`LibraryState`), and `model.player` (`PlayerState`). Simple view fields stay
flat on `AppModel`.

- **Stations:** `RadioStation` adds `state`, `is_local`, and `orphaned` to
  radio-browser metadata. Local stations use `local-<uuid>` IDs and are
  editable; remote stations are read-only.
- **Refresh:** remote stations refresh on startup through the batch
  `refresh_library` command (`/json/stations/byuuid`). A failed batch discards
  the whole result so stations are not falsely marked orphaned.
- **Sorting:** `AppConfig` persists library order and sort settings;
  `model.library.order` caches the sorted view. `config.stations` stays in
  custom order. The cache rebuilds only when the library revision or sort
  settings change.
- **Runtime:** tests inject a recording `Commands` fake; production uses
  `AppRuntime` (Soup session, GStreamer player, 500 ms debounced config
  writer). Async results dispatch back through the captured dispatch.
- **Persistence:** JSON at `$XDG_CONFIG_HOME/gradio/config.json` (default
  `~/.config/gradio/config.json`). Unparseable files start empty and are backed
  up as `config.json.corrupt` before the next save. Caches live under
  `$XDG_CACHE_HOME/gradio/`; the GTK3 `~/.local/share/gradio/gradio.db` is
  never read.

`JsonUtil` (`src/model/json-util.vala`) holds the "parse and return null on bad
input" helpers (`object_from`, `string_member`, `object_member`,
`array_member`, `int_member`) used by the model (station JSON parsing).
`src/cast/` uses the identical `Cast.Utils` (`src/cast/cast-util.vala`) copy;
`Cast.Utils` itself has no Gradio dependency, though `CastService` still uses
Gradio/Elmish messages. The two copies are tested separately in
`tests/test_json_util.vala` and `tests/test_cast_util.vala`, and
`test_cast_util.vala` also compares both implementations deeply over a shared
corpus (including wrong-typed and out-of-range members) so drift in the covered
behavior fails the suite. The copy exists so the eventual cast library can drop
its temporary Gradio message dependency without also adopting the model's JSON
helper.

## Messages: plain classes + enum discriminator

Every message is a plain class subclass of `Gradio.Message` — neither
`GLib.Object` nor `[Compact]` — with a `MessageKind` discriminator. Dispatch
switches on `kind`, then reads payloads with `is`/`as` casts.

Plain classes are required by the generic core: valac needs ref-counting and
type information to store a message beyond the dispatch scope, and rejects
compact classes and structs as generic type arguments. Do not change this
without reworking the core.

## updateModel, commands, subscriptions

`updateModel(msg, model, commands)` switches on `MessageKind`, calls a pure
`update_<case>` helper, then refreshes the sort cache. It only mutates the model
and returns a `Cmd` or `null`: no IO, dialogs, GTK, or threads. Messages from
worker threads are marshalled to the main loop first, so model mutation is
race-free.

A `Cmd` bundles work to run after the update and receives `dispatch`, so async
work can report back:

```vala
cmd = new Elmish.Cmd<Gradio.Message> ((dispatch) => {
    save_async.begin (path, snapshot, (obj, res) => {
        var ok = save_async.end (res, out error);
        dispatch (ok
            ? (Gradio.Message) new SavedMessage ()
            : (Gradio.Message) new SaveFailedMessage (error));
    });
});
```

GIO async IO runs on GIO's worker thread and calls back on the main loop; the
result re-enters the loop as a message, so the view never handles IO results.

**Gotchas:**

- `string[]` is not ref-counted. If a Cmd reads the array later, copy it inside
  the sub.
- Returned Cmds must terminate. `Cmd.exec` runs synchronously inside
  `process()`, so a sub that synchronously re-dispatches its trigger recurses
  until stack overflow. Dispatch later via async callbacks.

`program.start(init_cmd)` runs an optional command when the view is created.
`program.add_subscription(sub)` runs an app-lifetime source with `dispatch`.
Components can own their message type; `Cmd.map` lifts a child command into the
parent's message space (see `src/elmish.vala`).

## Feature slices

Large features get their own message, state, update, and test files, but keep
one central dispatcher and one `MessageKind` enum:

| Feature | Messages | State | Update | Tests |
|---|---|---|---|---|
| Search/discover | `src/model/search-messages.vala` | `SearchState`, `DiscoverState` | `src/update/search-update.vala` | `tests/test_search_update.vala` |
| Library | `src/model/library-messages.vala` | `LibraryState` | `src/update/library-update.vala` | `tests/test_library_update.vala`, `tests/test_library_state.vala` |
| Player | `src/model/player-messages.vala` | `PlayerState` | `src/update/player-update.vala` | `tests/test_player_update.vala`, `tests/test_player_state.vala` |
| Cast | `src/model/cast-messages.vala` | `CastState` | `src/update/cast-update.vala` | `tests/test_cast_update.vala` |
| Shell | `src/model/shell-messages.vala` | flat on `AppModel` | `src/update/shell-update.vala` | `tests/test_shell_update.vala` |

`updateModel` keeps the single compiler-checked switch; moved handlers are
`internal`, not a second dispatch layer. There is no per-feature enum and no
per-feature `Message` base.

Handlers take the narrowest command capability they use. Feature interfaces are
`LibraryCommands`, `PlayerCommands`, `CastCommands`, `ShellCommands`, and
`SearchCommands`; shared methods live on small base interfaces
(`ConfigCommands.save_config`, `FaviconCommands.load_favicons`,
`SleepCommands.inhibit_sleep`/`release_sleep`, `VolumeCommands.set_volume`).
`Commands` and `AppRuntime` implement every capability, so production wiring
stays unchanged and the recording fakes keep working. A handler that calls
across feature boundaries (routing, recursive `updateModel`, play/stop) keeps
the full `Commands` type. Add a capability interface when a feature's handler
set stops touching most of `Commands`, not for symmetry.

Nested state is used when it prevents illegal field combinations or owns a
decision rule (cast reconnect policy, discover error gating, library sort
cache, playback transitions). Do not nest a group just to shorten `AppModel`;
simple fields stay flat.

`PlayerState.state` (`PlaybackState.IDLE|PLAYING|PAUSED|STOPPED|FAILED|RECONNECTING`)
is the source of truth. `playing`, `playback_stopped`, and `playback_failed`
are read-only derived flags for MPRIS, the view, and recovery paths;
production handlers write through `mark_playing`, `mark_paused`,
`mark_stopped`, `mark_failed`, `note_pipeline_stopped`, and
`mark_reconnecting`. A reconnecting session keeps an explicit stop visible
(`STOPPED`) and turns a failure into `STOPPED`; a pipeline that stops on its
own is a pause unless it was already stopped or failed.

**Do not:** replace messages with MVVM setters/bindings, generate messages or
add a visitor hierarchy, reintroduce a `default` case in `updateModel`, or
rewrite `StationList` to `ListStore` as part of a model refactor. Each was
evaluated and rejected or deferred; see the structure refactor notes.

## updateView: the imperative half

`updateView(msg, model, view)` mutates widgets. It is not a pure render: it
applies the message and re-reads the model. Widget signals become messages;
application state belongs in the model, while transient widget state (entry
text, focus) may stay in the view.

View updates are coalesced: bursts of messages collapse into one idle callback
that re-renders from the model with the latest message. So `updateView` must
render from `model`; `msg` is a kind hint only, because intermediate payloads
are intentionally dropped. UI state that must survive a coalesced update is
therefore model state (`details_*`, `editor_*`) even though the widgets
themselves stay view-owned.

## Threading and async IO

The GTK main thread must never block on IO. `updateModel` stays pure and
synchronous; a `Cmd.sub` starts asynchronous work and returns immediately. Long
work runs in a subsystem owner (GIO async, a worker task, or the player
controller thread) and reports results through `dispatch`, never by mutating the
model or widgets from a worker.

Forbidden on the main thread: blocking file IO, directory scans, `Bus.get_sync`,
`call_*_sync`, raw socket/TLS reads or writes, `tls.close`, `Thread.usleep`, and
`playbin.set_state` calls that can wait. Short CPU work (small JSON
serialization, string formatting) is allowed.

Two explicit exceptions are outside the interactive loop: startup config load
before `app.run()`, and the final config flush during shutdown.

## Cast support

Casting is a routing target: `PlaybackTarget.LOCAL|CAST` lives in the model and
`updateModel` stops one transport before starting the other. See [CAST.md](CAST.md)
for the GTK-free `src/cast/` layer: discovery, session lifecycle, adoption, and
track titles.
