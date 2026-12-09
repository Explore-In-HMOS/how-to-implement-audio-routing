import { audio } from '@kit.AudioKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { AudioDeviceInfo } from '../model/AudioDeviceInfo';
import Logger from '../common/Logger';

const TAG = 'RoutingManager';

export type DeviceChangeHandler = (type: audio.DeviceChangeType, devices: AudioDeviceInfo[]) => void;
export type PreferredDeviceHandler = (device: AudioDeviceInfo | undefined) => void;

/**
 * Wraps audio.AudioRoutingManager (use cases 1-3).
 * Each page owns its own instance so it can release only its own listeners.
 */
export class RoutingManager {
  private routingManager: audio.AudioRoutingManager = audio.getAudioManager().getRoutingManager();
  private deviceChangeCallback: ((action: audio.DeviceChangeAction) => void) | undefined = undefined;
  private preferredCallback: ((descriptors: audio.AudioDeviceDescriptors) => void) | undefined = undefined;

  /** Use case 1: every connected output device. */
  getOutputDevices(): AudioDeviceInfo[] {
    try {
      const descriptors = this.routingManager.getDevicesSync(audio.DeviceFlag.OUTPUT_DEVICES_FLAG);
      return AudioDeviceInfo.fromDescriptors(descriptors);
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `getDevicesSync failed, code=${err.code}, message=${err.message}`);
      return [];
    }
  }

  /** Use case 2: device connect / disconnect events. */
  subscribeDeviceChange(handler: DeviceChangeHandler): void {
    this.unsubscribeDeviceChange();
    this.deviceChangeCallback = (action: audio.DeviceChangeAction) => {
      Logger.info(TAG, `deviceChange type=${action.type}, count=${action.deviceDescriptors.length}`);
      handler(action.type, AudioDeviceInfo.fromDescriptors(action.deviceDescriptors));
    };
    try {
      this.routingManager.on('deviceChange', audio.DeviceFlag.OUTPUT_DEVICES_FLAG, this.deviceChangeCallback);
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `on deviceChange failed, code=${err.code}, message=${err.message}`);
    }
  }

  unsubscribeDeviceChange(): void {
    if (this.deviceChangeCallback) {
      this.routingManager.off('deviceChange', this.deviceChangeCallback);
      this.deviceChangeCallback = undefined;
    }
  }

  /** Use case 3: the device a stream with this renderer info would play on right now. */
  async getPreferredDevice(rendererInfo: audio.AudioRendererInfo): Promise<AudioDeviceInfo | undefined> {
    const descriptors = await this.routingManager.getPreferOutputDeviceForRendererInfo(rendererInfo);
    return descriptors.length > 0 ? AudioDeviceInfo.from(descriptors[0]) : undefined;
  }

  /** Use case 3: notified whenever that preferred device changes. */
  subscribePreferredDeviceChange(rendererInfo: audio.AudioRendererInfo, handler: PreferredDeviceHandler): void {
    this.unsubscribePreferredDeviceChange();
    this.preferredCallback = (descriptors: audio.AudioDeviceDescriptors) => {
      handler(descriptors.length > 0 ? AudioDeviceInfo.from(descriptors[0]) : undefined);
    };
    try {
      this.routingManager.on('preferOutputDeviceChangeForRendererInfo', rendererInfo, this.preferredCallback);
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `on preferOutputDeviceChange failed, code=${err.code}, message=${err.message}`);
    }
  }

  unsubscribePreferredDeviceChange(): void {
    if (this.preferredCallback) {
      this.routingManager.off('preferOutputDeviceChangeForRendererInfo', this.preferredCallback);
      this.preferredCallback = undefined;
    }
  }

  /** Call from aboutToDisappear() to avoid leaks and duplicate callbacks. */
  release(): void {
    this.unsubscribeDeviceChange();
    this.unsubscribePreferredDeviceChange();
  }
}
