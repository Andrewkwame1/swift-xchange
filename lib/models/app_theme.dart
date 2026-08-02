// Mirrors Flutter's ThemeMode rather than reusing it, so the persistence
// layer stores our own stable `.name` string and is not coupled to a
// framework enum that could be reordered or extended upstream.
//
// `system` is supported by ThemeViewModel but is not currently reachable from
// the UI — the Settings dialog offers only a light/dark switch.
enum AppThemeMode { light, dark, system }
