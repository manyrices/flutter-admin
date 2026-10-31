// 平台无关的门面：Web 编译到 web 实现，VM/桌面编译到 io 实现，其余落到 stub。
// 不能直接 import better_player_windows —— 它依赖 dart:ffi，Web 编译会直接报错。
export 'live_seek_guard_stub.dart'
    if (dart.library.io) 'live_seek_guard_io.dart'
    if (dart.library.js_interop) 'live_seek_guard_web.dart';
