import { audio } from '@kit.AudioKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { PlayerManager } from '../manager/PlayerManager';
import { AudioDeviceInfo } from '../model/AudioDeviceInfo';
import { Constants } from '../common/Constants';
import { DeviceTypeUtil } from '../common/DeviceTypeUtil';
import {
  appendLog, DeviceCard, EventLogView, HintText,
  LogEntry,
  NoticeText, PRIMARY_BUTTON, SectionTitle, WearableTitle
} from '../common/CommonViews';
import Logger from '../common/Logger';

const TAG = 'PlaybackPage';

/**
 * Use case 4: pause when the playing device becomes unavailable.
 * Use case 5: keep playing when a new device becomes available.
 */
@Component
export struct PlaybackPage {
  @State ready: boolean = false;
  @State playing: boolean = false;
  @State autoPause: boolean = true;
  @State current: AudioDeviceInfo | undefined = undefined;
  @State logs: LogEntry[] = [];
  private player: PlayerManager = new PlayerManager(Constants.MUSIC_RENDERER_INFO);

  aboutToAppear(): void {
    this.player.setListener({
      onPlayingChanged: (playing: boolean) => {
        this.playing = playing;
      },
      onOutputDeviceChanged: (devices: AudioDeviceInfo[], reason: audio.AudioStreamDeviceChangeReason,
        autoPaused: boolean) => {
        this.handleDeviceChange(devices, reason, autoPaused);
      }
    });
    this.initPlayer();
  }

  aboutToDisappear(): void {
    this.player.release();
  }

  private async initPlayer(): Promise<void> {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    try {
      await this.player.init(context, 'audio');
      this.ready = true;
      const devices = await this.player.getCurrentDevices();
      this.current = devices.length > 0 ? devices[0] : undefined;
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `init failed, code=${err.code}, message=${err.message}`);
      this.logs = appendLog(this.logs, `Init failed: ${err.message}`);
    }
  }

  private handleDeviceChange(devices: AudioDeviceInfo[], reason: audio.AudioStreamDeviceChangeReason,
    autoPaused: boolean): void {
    this.current = devices.length > 0 ? devices[0] : undefined;
    const target = this.current ? this.current.label : 'none';
    let message = `${DeviceTypeUtil.getReasonLabel(reason)} → ${target}`;
    if (autoPaused) {
      message += ' (paused)';
      this.toast('Output device lost — paused');
    } else if (reason === audio.AudioStreamDeviceChangeReason.REASON_NEW_DEVICE_AVAILABLE && this.playing) {
      this.toast(`Continuing on ${target}`);
    }
    this.logs = appendLog(this.logs, message);
  }

  private async togglePlay(): Promise<void> {
    try {
      if (this.playing) {
        await this.player.pause();
      } else {
        await this.player.play();
      }
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `toggle failed, code=${err.code}, message=${err.message}`);
    }
  }

  private toast(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message: message });
  }

  build() {
    NavDestination() {
      Scroll() {
        Column({ space: 8 }) {
          WearableTitle('Playback')
          SectionTitle('Now playing on')
          if (this.current) {
            DeviceCard({
              deviceType: this.current.type,
              title: this.current.label,
              subtitle: this.current.detail,
              highlighted: this.playing
            })
          } else {
            NoticeText('Output device unknown.')
          }

          Button(this.playing ? 'Pause' : 'Play')
            .attributeModifier(PRIMARY_BUTTON)
            .enabled(this.ready)
            .onClick(() => {
              this.togglePlay();
            })

          Row({ space: 4 }) {
            Column({ space: 2 }) {
              Text('Auto-pause')
                .fontSize($r('app.float.font_body'))
                .fontColor($r('app.color.text_primary'))
              HintText('Reacts to REASON_OLD_DEVICE_UNAVAILABLE')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            Toggle({ type: ToggleType.Switch, isOn: this.autoPause })
              .selectedColor($r('app.color.brand'))
              .onChange((isOn: boolean) => {
                this.autoPause = isOn;
                this.player.autoPauseOnDeviceLost = isOn;
              })
          }
          .width('100%')
          .padding($r('app.float.card_padding'))
          .borderRadius($r('app.float.card_radius'))
          .backgroundColor($r('app.color.card_background'))

          HintText('Try it: play through Bluetooth earbuds, then put them back in the case. ' +
            'Connect earbuds while playing to hear the stream move without a pause.')
          EventLogView({ logs: this.logs })
        }
        .padding({
          left: $r('app.float.page_padding_horizontal'),
          right: $r('app.float.page_padding_horizontal'),
          top: $r('app.float.page_padding_top'),
          bottom: $r('app.float.page_padding_bottom')
        })
      }
      .scrollBar( BarState.Off)
      .height('100%')
      .align(Alignment.Top)
    }
    .title('Playback & auto-pause')
    .hideTitleBar(true)
    .backgroundColor($r('app.color.page_background'))
  }
}
