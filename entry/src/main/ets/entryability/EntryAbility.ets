import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import Logger from '../common/Logger';

const TAG = 'EntryAbility';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    Logger.info(TAG, 'onCreate');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        Logger.error(TAG, `loadContent failed, code=${err.code}, message=${err.message}`);
        return;
      }
      Logger.info(TAG, 'loadContent succeeded');
    });
  }

  onDestroy(): void {
    Logger.info(TAG, 'onDestroy');
  }
}
