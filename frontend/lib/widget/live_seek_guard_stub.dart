// Web 等没有 dart:io 的平台上的空实现。
//
// 这些平台不会用到 better_player_windows，也不需要屏蔽直播 seek。

void installLiveSeekGuard() {}

void registerLiveUrl(String url) {}
