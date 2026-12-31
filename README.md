> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/how-to-implement-audio-routing/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How To Implement Audio Routing

This codelab shows how a HarmonyOS watch app finds out where its sound comes out, the built-in speaker or a connected Bluetooth audio device, and how it reacts when that output changes while audio is playing.

# Preview

<div align="center">
    <img src="screenshots/a1.png" width="24%">
    <img src="screenshots/a2.png" width="24%">
    <img src="screenshots/a3.png" width="24%">
    <img src="screenshots/a4.png" width="24%">
</div>

# Use Cases

**List the available output devices** - When the page opens, the app reads every connected output device, such as the watch speaker and paired Bluetooth earbuds or headphones. It uses `AudioRoutingManager.getDevicesSync()` with `DeviceFlag.OUTPUT_DEVICES_FLAG` and shows each device's type and name in a list.

**Watch devices connect and disconnect** - The app subscribes to `on('deviceChange')`. When the user connects or disconnects Bluetooth earbuds, the list refreshes in real time and a toast shows "Connected" or "Disconnected". The listener is removed with `off('deviceChange')` when the page is destroyed.

**Show which device is currently playing** - For music playback (`STREAM_USAGE_MUSIC`), the app calls `getPreferOutputDeviceForRendererInfo()` to find the highest-priority output device and highlights it in the UI. It also listens to `on('preferOutputDeviceChangeForRendererInfo')`, so the "Music would play on" card updates automatically when routing changes.

**Pause playback when earbuds are disconnected** - While music plays through Bluetooth earbuds, the app listens to the `AudioRenderer` event `on('outputDeviceChangeWithInfo')`. If the reason is `REASON_OLD_DEVICE_UNAVAILABLE` (earbuds put back in the case, Bluetooth turned off, earbuds out of range), playback pauses and the UI switches to the paused state, so audio never unexpectedly starts playing from the watch speaker. Auto-pause can be turned off with a switch on the page.

**Continue playback on a newly connected device** - When the reason is `REASON_NEW_DEVICE_AVAILABLE` (earbuds taken out of the case or connected), the app keeps playing and updates the output indicator, giving a seamless hand-off from the watch speaker to the earbuds.

# Tech Stack

- **Languages:** ArkTS
- **Framework:** HarmonyOS SDK 6.1.1(24)
- **Tools:** DevEco Studio 6.1.1 Release
- **Libraries:** @kit.AudioKit, @kit.BasicServicesKit, @kit.AvSessionKit

# Directory Structure

```
AudioRouting/
├── AppScope/
│   ├── app.json5                          // App-level configuration
│   └── resources/                         // App icon and name
└── entry/
    └── src/main/
        ├── ets/
        │   ├── pages/
        │   │   ├── Index.ets              // Home: use-case list
        │   │   ├── DeviceListPage.ets     // Use case: list, watch, preferred device
        │   │   └── PlaybackPage.ets       // Use case: auto-pause / continue
        │   ├── manager/
        │   │   ├── RoutingManager.ets     // Wraps AudioRoutingManager
        │   │   └── PlayerManager.ets      // AudioRenderer lifecycle, device events, AVSession
        │   ├── model/
        │   │   └── AudioDeviceInfo.ets    // Device view model
        │   └── common/
        │       ├── CommonViews.ets        // DeviceCard, EventLogView, titles, button modifier
        │       ├── Constants.ets          // Stream / renderer info, route names
        │       ├── DeviceAdapter.ets      // Watch layout decisions (spacing, alignment, hints)
        │       ├── DeviceTypeUtil.ets     // DeviceType → label / icon, reason labels
        │       ├── Logger.ets             // hilog wrapper
        │       └── PcmLoader.ets          // Loops the raw PCM sample into renderer buffers
        ├── resources/
        │   ├── base/element/               // Strings, light colors, default sizes
        │   ├── dark/element/color.json     // Dark theme colors
        │   ├── wearable/element/float.json // Watch sizes (paddings, fonts, buttons)
        │   ├── base/media/                 // Device icons
        │   ├── base/profile/main_pages.json
        │   └── rawfile/
        │       └── sample.pcm             // 48 kHz, stereo, 16-bit LE sample tone
        └── module.json5                   // Module configuration
```

# Constraints and Restrictions

## Supported Devices

- Huawei Watch 5

# License

**How To Implement Audio Routing** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
