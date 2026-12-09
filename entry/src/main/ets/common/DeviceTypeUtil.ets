import { audio } from '@kit.AudioKit';

/**
 * Maps Audio Kit enums to labels and icons for the UI.
 */
export class DeviceTypeUtil {
  static getLabel(type: audio.DeviceType): string {
    switch (type) {
      case audio.DeviceType.EARPIECE:
        return 'Earpiece';
      case audio.DeviceType.SPEAKER:
        return 'Speaker';
      case audio.DeviceType.WIRED_HEADSET:
        return 'Wired headset';
      case audio.DeviceType.WIRED_HEADPHONES:
        return 'Wired headphones';
      case audio.DeviceType.BLUETOOTH_SCO:
        return 'Bluetooth (call)';
      case audio.DeviceType.BLUETOOTH_A2DP:
        return 'Bluetooth (media)';
      case audio.DeviceType.USB_HEADSET:
        return 'USB headset';
      case audio.DeviceType.DEFAULT:
        return 'System default';
      default:
        return `Other device (${type})`;
    }
  }

  static getIcon(type: audio.DeviceType): Resource {
    switch (type) {
      case audio.DeviceType.EARPIECE:
        return $r('app.media.ic_earpiece');
      case audio.DeviceType.SPEAKER:
        return $r('app.media.ic_speaker');
      case audio.DeviceType.WIRED_HEADSET:
      case audio.DeviceType.WIRED_HEADPHONES:
        return $r('app.media.ic_headset');
      case audio.DeviceType.BLUETOOTH_SCO:
      case audio.DeviceType.BLUETOOTH_A2DP:
        return $r('app.media.ic_bluetooth');
      case audio.DeviceType.USB_HEADSET:
        return $r('app.media.ic_usb');
      default:
        return $r('app.media.ic_unknown');
    }
  }

  static getReasonLabel(reason: audio.AudioStreamDeviceChangeReason): string {
    switch (reason) {
      case audio.AudioStreamDeviceChangeReason.REASON_NEW_DEVICE_AVAILABLE:
        return 'New device available';
      case audio.AudioStreamDeviceChangeReason.REASON_OLD_DEVICE_UNAVAILABLE:
        return 'Old device unavailable';
      case audio.AudioStreamDeviceChangeReason.REASON_OVERRODE:
        return 'Overridden by user or system';
      default:
        return 'Unknown reason';
    }
  }
}
