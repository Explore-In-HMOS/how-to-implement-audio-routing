import { audio } from '@kit.AudioKit';
import { avSession } from '@kit.AVSessionKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { AudioDeviceInfo } from '../model/AudioDeviceInfo';
import { Constants } from '../common/Constants';
import { PcmLoader } from '../common/PcmLoader';
import Logger from '../common/Logger';

const TAG = 'PlayerManager';

export interface PlayerListener {
  onPlayingChanged?: (playing: boolean) => void;
  onOutputDeviceChanged?: (devices: AudioDeviceInfo[], reason: audio.AudioStreamDeviceChangeReason,
    autoPaused: boolean) => void;
}

/**
 * AudioRenderer lifecycle plus stream-level routing events (use cases 4-5).
 * Optionally registers an AVSession so the system knows about the stream.
 */
export class PlayerManager {
  /** Use case 4: pause when the device that was playing goes away. */
  autoPauseOnDeviceLost: boolean = true;

  private rendererInfo: audio.AudioRendererInfo;
  private renderer: audio.AudioRenderer | undefined = undefined;
  private session: avSession.AVSession | undefined = undefined;
  private pcm: PcmLoader = new PcmLoader();
  private listener: PlayerListener = {};
  private pausedByInterrupt: boolean = false;

  constructor(rendererInfo: audio.AudioRendererInfo) {
    this.rendererInfo = rendererInfo;
  }

  setListener(listener: PlayerListener): void {
    this.listener = listener;
  }

  async init(context: common.UIAbilityContext, sessionType?: avSession.AVSessionType): Promise<void> {
    if (this.renderer) {
      return;
    }
    await this.pcm.load(context, Constants.SAMPLE_FILE);
    const options: audio.AudioRendererOptions = {
      streamInfo: Constants.STREAM_INFO,
      rendererInfo: this.rendererInfo
    };
    this.renderer = await audio.createAudioRenderer(options);
    this.renderer.on('writeData', this.writeDataCallback);
    this.renderer.on('outputDeviceChangeWithInfo', this.deviceChangeCallback);
    this.renderer.on('audioInterrupt', this.interruptCallback);

    if (sessionType !== undefined) {
      await this.createSession(context, sessionType);
    }
    Logger.info(TAG, `renderer created, usage=${this.rendererInfo.usage}`);
  }

  isPlaying(): boolean {
    return this.renderer !== undefined && this.renderer.state === audio.AudioState.STATE_RUNNING;
  }

  async play(): Promise<void> {
    if (!this.renderer || this.isPlaying()) {
      return;
    }
    const state = this.renderer.state;
    if (state !== audio.AudioState.STATE_PREPARED && state !== audio.AudioState.STATE_PAUSED &&
      state !== audio.AudioState.STATE_STOPPED) {
      Logger.warn(TAG, `cannot start from state ${state}`);
      return;
    }
    await this.renderer.start();
    await this.updateSessionState(avSession.PlaybackState.PLAYBACK_STATE_PLAY);
    this.notifyPlaying(true);
  }

  async pause(): Promise<void> {
    this.pausedByInterrupt = false;
    if (!this.renderer || !this.isPlaying()) {
      return;
    }
    await this.renderer.pause();
    await this.updateSessionState(avSession.PlaybackState.PLAYBACK_STATE_PAUSE);
    this.notifyPlaying(false);
  }
  async stop(): Promise<void> {
    if (!this.renderer) {
      return;
    }
    const state = this.renderer.state;
    if (state === audio.AudioState.STATE_RUNNING || state === audio.AudioState.STATE_PAUSED) {
      await this.renderer.stop();
    }
    this.pausedByInterrupt = false;
    this.pcm.reset();
    await this.updateSessionState(avSession.PlaybackState.PLAYBACK_STATE_STOP);
    this.notifyPlaying(false);
  }

  /** Back to the start of the sample, playing. */
  async restart(): Promise<void> {
    this.pcm.reset();
    await this.play();
  }

  async getCurrentDevices(): Promise<AudioDeviceInfo[]> {
    if (!this.renderer) {
      return [];
    }
    const descriptors = await this.renderer.getCurrentOutputDevices();
    return AudioDeviceInfo.fromDescriptors(descriptors);
  }

  async release(): Promise<void> {
    const renderer = this.renderer;
    this.renderer = undefined;
    if (renderer) {
      try {

        renderer.off('writeData', this.writeDataCallback);
        renderer.off('outputDeviceChangeWithInfo', this.deviceChangeCallback);
        renderer.off('audioInterrupt', this.interruptCallback);
        if (renderer.state === audio.AudioState.STATE_RUNNING || renderer.state === audio.AudioState.STATE_PAUSED) {
          await renderer.stop();
        }
        await renderer.release();
      } catch (e) {
        const err = e as BusinessError;
        Logger.error(TAG, `release renderer failed, code=${err.code}, message=${err.message}`);
      }
    }
    const session = this.session;
    this.session = undefined;
    if (session) {
      try {
        session.off('play');
        session.off('pause');
        session.off('stop');
        session.off('playNext');
        session.off('playPrevious');
        await session.deactivate();
        await session.destroy();
      } catch (e) {
        const err = e as BusinessError;
        Logger.error(TAG, `destroy session failed, code=${err.code}, message=${err.message}`);
      }
    }
    this.pcm.reset();
  }

  private writeDataCallback = (buffer: ArrayBuffer): audio.AudioDataCallbackResult => {
    this.pcm.fill(buffer);
    return audio.AudioDataCallbackResult.VALID;
  };

  /** Use cases 4 and 5: react to the stream's output device changing, with the reason. */
  private deviceChangeCallback = (info: audio.AudioStreamDeviceChangeInfo): void => {
    const devices = AudioDeviceInfo.fromDescriptors(info.devices);
    Logger.info(TAG, `outputDeviceChangeWithInfo reason=${info.changeReason}`);
    let autoPaused = false;
    if (info.changeReason === audio.AudioStreamDeviceChangeReason.REASON_OLD_DEVICE_UNAVAILABLE &&
      this.autoPauseOnDeviceLost && this.isPlaying()) {
      // Earbuds back in the case, Bluetooth off, out of range... never blast audio from the watch speaker.
      this.pause();
      autoPaused = true;
    }
    // REASON_NEW_DEVICE_AVAILABLE: keep playing, the stream has already moved to the new device.
    if (this.listener.onOutputDeviceChanged) {
      this.listener.onOutputDeviceChanged(devices, info.changeReason, autoPaused);
    }
  };

  /** Audio focus: keep UI and AVSession in sync when the system pauses, stops or resumes us. */
  private interruptCallback = (event: audio.InterruptEvent): void => {
    Logger.info(TAG, `audioInterrupt forceType=${event.forceType}, hintType=${event.hintType}`);
    if (event.forceType === audio.InterruptForceType.INTERRUPT_FORCE) {
      // The system has already applied the action to the renderer; only update our state.
      switch (event.hintType) {
        case audio.InterruptHint.INTERRUPT_HINT_PAUSE:
          this.pausedByInterrupt = true;
          this.updateSessionState(avSession.PlaybackState.PLAYBACK_STATE_PAUSE);
          this.notifyPlaying(false);
          break;
        case audio.InterruptHint.INTERRUPT_HINT_STOP:
          this.pausedByInterrupt = false;
          this.updateSessionState(avSession.PlaybackState.PLAYBACK_STATE_STOP);
          this.notifyPlaying(false);
          break;
        default:
        // DUCK / UNDUCK: the system lowers and restores the volume itself.
          break;
      }
    } else if (event.hintType === audio.InterruptHint.INTERRUPT_HINT_RESUME && this.pausedByInterrupt) {
      // Resume only if the pause came from the interrupt, never after a user pause.
      this.pausedByInterrupt = false;
      this.play();
    }
  };

  private async createSession(context: common.UIAbilityContext, type: avSession.AVSessionType): Promise<void> {
    const metadata: avSession.AVMetadata = {
      assetId: '0001',
      title: 'Routing Sample Tone',
      artist: 'Audio Routing Codelab',
      duration: 6000
    };
    this.session = await avSession.createAVSession(context, 'AudioRoutingCodelab', type);
    await this.session.setAVMetadata(metadata);
    await this.updateSessionState(avSession.PlaybackState.PLAYBACK_STATE_PREPARE);
    this.session.on('play', () => {
      this.play();
    });
    this.session.on('pause', () => {
      this.pause();
    });
    this.session.on('stop', () => {
      this.stop();
    });
    // The codelab has a single looping track, so next and previous restart it.
    this.session.on('playNext', () => {
      this.restart();
    });
    this.session.on('playPrevious', () => {
      this.restart();
    });

    await this.session.activate();
  }

  private async updateSessionState(state: avSession.PlaybackState): Promise<void> {
    if (!this.session) {
      return;
    }
    const playbackState: avSession.AVPlaybackState = {
      state: state,
      loopMode: avSession.LoopMode.LOOP_MODE_SINGLE
    };
    try {
      await this.session.setAVPlaybackState(playbackState);
    } catch (e) {
      const err = e as BusinessError;
      Logger.error(TAG, `setAVPlaybackState failed, code=${err.code}, message=${err.message}`);
    }
  }

  private notifyPlaying(playing: boolean): void {
    if (this.listener.onPlayingChanged) {
      this.listener.onPlayingChanged(playing);
    }
  }
}
