# AGP 9 / R8 full mode strips reflective no-arg constructors unless explicitly
# kept. androidx.room:room-runtime:2.6.1 (pulled in by WorkManager 2.10.0)
# only declares `-keep class * extends androidx.room.RoomDatabase` without
# `<init>()`, causing WorkDatabase_Impl.<init>() to be removed and crashing
# inside androidx.startup.InitializationProvider at app launch.
-keep class * extends androidx.room.RoomDatabase {
    <init>();
}
-keep class androidx.work.impl.WorkDatabase_Impl { *; }

# Keep WorkManager worker and ForegroundService classes instantiated by the
# Android framework / WorkManager reflection.
-keep class io.github.u4e0a.oncue.OnCueCatchupWorker { *; }
-keep class io.github.u4e0a.oncue.OnCueSyncForegroundService { *; }
