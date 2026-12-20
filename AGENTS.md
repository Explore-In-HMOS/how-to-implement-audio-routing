# How To Implement Audio Routing

HarmonyOS smart watch codelab about where audio comes out. The home page lists two use cases: `DeviceListPage` lists output devices (`getDevicesSync(OUTPUT_DEVICES_FLAG)`), refreshes on `deviceChange` with a toast, and shows the preferred device for music (`getPreferOutputDeviceForRendererInfo` plus its change event); `PlaybackPage` loops a raw PCM sample through an `AudioRenderer` with an AVSession and pauses when Bluetooth earbuds disconnect (`outputDeviceChangeWithInfo`, `REASON_OLD_DEVICE_UNAVAILABLE`), with a switch to turn auto-pause off. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | Smart wearable (HarmonyOS watch), `deviceTypes: ["wearable"]` |
| Language | ArkTS with ArkUI, Stage model |
| SDK | Compatible 6.0.0(20), target 6.1.1(24) (`build-profile.json5`) |
| Kits | Audio Kit (`AudioRoutingManager`, `AudioRenderer`), AVSession Kit (`avSession.createAVSession`, type `audio`), Basic Services Kit |
| Permissions | None |
| Tested on | Huawei Watch 5 |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Use-case list, hosts the two pages |
| `entry/src/main/ets/pages/DeviceListPage.ets` | Device list, connect/disconnect, preferred output card |
| `entry/src/main/ets/pages/PlaybackPage.ets` | Play/pause/stop, auto-pause switch, event log |
| `entry/src/main/ets/manager/RoutingManager.ets` | Wraps `AudioRoutingManager` queries and listeners |
| `entry/src/main/ets/manager/PlayerManager.ets` | `AudioRenderer` lifecycle, `writeData`, device change and interrupt callbacks, AVSession state |
| `entry/src/main/ets/common/PcmLoader.ets` | Loads `rawfile/sample.pcm` and loops it into renderer buffers |
| `entry/src/main/ets/common/Constants.ets` | Sample file name, stream info (48 kHz, stereo, S16LE), music renderer info, route names |
| `entry/src/main/ets/common/DeviceTypeUtil.ets`, `CommonViews.ets` | Device type labels/icons, reason labels, shared views |
| `entry/src/main/resources/wearable/element/float.json` | Watch sizes |

## Before it runs

- `PlayerManager.init` loads `sample.pcm` with `getRawFileContent`, but `entry/src/main/resources/rawfile/` is not in the repository. Add a 48 kHz, stereo, 16-bit little-endian raw PCM file named `sample.pcm` there, or playback init fails.
- Bluetooth routing needs a physical watch with paired earbuds.

## Build and run

1. Open the repository root in DevEco Studio 6.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature, or a manual profile with the watch UDID.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a watch. Device setup: [Run on a Smart Wearable](https://github.com/Explore-In-HMOS/hmos-index/blob/main/docs/GETTING_STARTED.md#5-run-on-a-smart-wearable).

## Conventions

- Remove every listener you add (`off('deviceChange')`, renderer `off`) and release the renderer and AVSession when the page goes away.
- The PCM format in `Constants.STREAM_INFO` must match the sample file.
- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
