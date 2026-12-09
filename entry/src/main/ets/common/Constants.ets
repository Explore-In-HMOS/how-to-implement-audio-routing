import { audio } from '@kit.AudioKit';

export class Constants {
  /** Raw PCM sample in resources/rawfile: 48 kHz, stereo, 16-bit little-endian. */
  static readonly SAMPLE_FILE: string = 'sample.pcm';

  /** Navigation route names. */
  static readonly PAGE_DEVICE_LIST: string = 'DeviceListPage';
  static readonly PAGE_PLAYBACK: string = 'PlaybackPage';

  /** Must match the format of SAMPLE_FILE. */
  static readonly STREAM_INFO: audio.AudioStreamInfo = {
    samplingRate: audio.AudioSamplingRate.SAMPLE_RATE_48000,
    channels: audio.AudioChannel.CHANNEL_2,
    sampleFormat: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
    encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
  };

  /** Music playback: routed to the watch speaker by default, to Bluetooth devices when connected. */
  static readonly MUSIC_RENDERER_INFO: audio.AudioRendererInfo = {
    usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
    rendererFlags: 0
  };
}
