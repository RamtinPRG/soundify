# Profile-mode performance QA

Run on a physical Android device with `flutter run --profile`. Use the Flutter
DevTools Performance and Memory views. Debug/widget-test timing is not a measure
of release rendering performance.

1. Record device, OS, refresh rate, commit, catalog size and network conditions.
2. Warm up once, then record three repeated 15–30 second traces for each scenario:
   Home scrolling; featured carousel; rapid search and result scrolling; opening
   mini-player and Now Playing repeatedly; changing tracks; playlist scrolling.
3. Compare UI and raster frame durations with the device frame budget (16.7 ms at
   60 Hz; 8.3 ms at 120 Hz). Record p50/p95, missed frames and trace location.
4. Record memory after cold launch, browsing 100 tracks, navigating away, and
   after revisiting. Observe decoded image cache size and sustained memory growth.
5. With playback active, verify the decorative equalizer is static in reduced
   motion and is not continuously repainting hidden branches.
6. Compare the thumbnail decode optimization before/after 10.6 using the same
   device, images and script. Check aspect ratio, sharpness, first load and reuse.

| Scenario | p95 UI | p95 raster | Missed frames | Memory | Result |
| --- | --- | --- | --- | --- | --- |
| Home / search scrolling | Pending | Pending | Pending | Pending | Pending |
| Player transitions | Pending | Pending | Pending | Pending | Pending |
| Playlist / image browsing | Pending | Pending | Pending | Pending | Pending |

The equalizer painter reuse test protects architecture, not measured frame rate.
