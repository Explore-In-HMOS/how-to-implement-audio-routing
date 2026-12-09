import { audio } from '@kit.AudioKit';
import { DeviceTypeUtil } from '../common/DeviceTypeUtil';

/**
 * UI-friendly view of an audio.AudioDeviceDescriptor.
 */
export class AudioDeviceInfo {
  id: number = -1;
  type: audio.DeviceType = audio.DeviceType.INVALID;
  label: string = '';
  name: string = '';

  static from(descriptor: audio.AudioDeviceDescriptor): AudioDeviceInfo {
    const info = new AudioDeviceInfo();
    info.id = descriptor.id;
    info.type = descriptor.deviceType;
    info.label = DeviceTypeUtil.getLabel(descriptor.deviceType);
    // Built-in devices usually have no display name; Bluetooth devices show the product name.
    const displayName = descriptor.displayName ?? '';
    info.name = displayName.length > 0 ? displayName : (descriptor.name ?? '');
    return info;
  }

  static fromDescriptors(descriptors: audio.AudioDeviceDescriptors): AudioDeviceInfo[] {
    const result: AudioDeviceInfo[] = [];
    descriptors.forEach((descriptor: audio.AudioDeviceDescriptor) => {
      result.push(AudioDeviceInfo.from(descriptor));
    });
    return result;
  }

  /** Detail line shown under the label. */
  get detail(): string {
    return this.name.length > 0 ? `${this.name} · id ${this.id}` : `id ${this.id}`;
  }
}
