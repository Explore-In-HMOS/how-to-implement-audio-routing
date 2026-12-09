import { audio } from '@kit.AudioKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { RoutingManager } from '../manager/RoutingManager';
import { AudioDeviceInfo } from '../model/AudioDeviceInfo';
import { Constants } from '../common/Constants';
import {
  appendLog, DeviceCard, EventLogView, HintText,
  LogEntry,
  NoticeText, SectionTitle, WearableTitle
} from '../common/CommonViews';
import Logger from '../common/Logger';

const TAG = 'DeviceListPage';

/**
 * Use case 1: list output devices.
 * Use case 2: watch devices connect and disconnect.
 * Use case 3: show (and follow) the device music would play on.
 */
@Component
export struct DeviceListPage {
  @State devices: AudioDeviceInfo[] = [];
  @State preferred: AudioDeviceInfo | undefined = undefined;
  @State logs: LogEntry[] = [];
  private routing: RoutingManager = new RoutingManager();

  aboutToAppear(): void {
    this.refreshDevices();
    this.refreshPreferred();
    this.routing.subscribeDeviceChange((type: audio.DeviceChangeType, changed: AudioDeviceInfo[]) => {
      this.onDeviceChange(type, changed);
    });
    this.routing.subscribePreferredDeviceChange(Constants.MUSIC_RENDERER_INFO,
      (device: AudioDeviceInfo | undefined) => {
        this.preferred = device;
        this.logs = appendLog(this.logs, `Preferred → ${device ? device.label : 'none'}`);
      });
  }

  aboutToDisappear(): void {
    this.routing.release();
  }

  private refreshDevices(): void {
    this.devices = this.routing.getOutputDevices();
  }

  private async refreshPreferred(): Promise<void> {
    try {
      this.preferred = await this.routing.getPreferredDevice(Constants.MUSIC_RENDERER_INFO);
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `getPreferredDevice failed, code=${err.code}, message=${err.message}`);
    }
  }

  private onDeviceChange(type: audio.DeviceChangeType, changed: AudioDeviceInfo[]): void {
    const action = type === audio.DeviceChangeType.CONNECT ? 'Connected' : 'Disconnected';
    const names = changed.map((device: AudioDeviceInfo) => device.label).join(', ');
    this.logs = appendLog(this.logs, `${action}: ${names}`);
    this.getUIContext().getPromptAction().showToast({ message: `${action}: ${names}` });
    this.refreshDevices();
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 8 }) {
          WearableTitle('Output devices')
          SectionTitle('Music would play on')
          if (this.preferred) {
            DeviceCard({
              deviceType: this.preferred.type,
              title: this.preferred.label,
              subtitle: this.preferred.detail,
              highlighted: true
            })
          } else {
            NoticeText('No preferred output device found.')
          }

          // Inline Text (not SectionTitle) so the count refreshes with state.
          Text(`Connected outputs (${this.devices.length})`)
            .fontSize($r('app.float.font_label'))
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: 4 })
          ForEach(this.devices, (device: AudioDeviceInfo) => {
            DeviceCard({
              deviceType: device.type,
              title: device.label,
              subtitle: device.detail,
              highlighted: false
            })
          }, (device: AudioDeviceInfo) => `${device.id}_${device.type}`)

          HintText('Connect or disconnect Bluetooth earbuds to see the list update live.')
          EventLogView({ logs: this.logs })
        }
        .padding({
          left: $r('app.float.page_padding_horizontal'),
          right: $r('app.float.page_padding_horizontal'),
          top: $r('app.float.page_padding_top'),
          bottom: $r('app.float.page_padding_bottom')
        })
      }
      .scrollBar(BarState.Off)
      .height('100%')
      .align(Alignment.Top)
    }
    .title('Output devices')
    .hideTitleBar(true)
    .backgroundColor($r('app.color.page_background'))
  }
}
