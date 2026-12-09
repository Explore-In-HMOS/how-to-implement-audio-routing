import { Constants } from '../common/Constants';
import { WearableTitle } from '../common/CommonViews';
import { DeviceListPage } from './DeviceListPage';
import { PlaybackPage } from './PlaybackPage';

interface UseCaseItem {
  title: string;
  route: string;
}

@Entry
@Component
struct Index {
  @Provide('pathStack') pathStack: NavPathStack = new NavPathStack();
  private items: UseCaseItem[] = [
    {
      title: 'Output devices',
      route: Constants.PAGE_DEVICE_LIST
    },
    {
      title: 'Playback & auto-pause',
      route: Constants.PAGE_PLAYBACK
    }
  ];

  @Builder
  pageMap(name: string, param: Object) {
    if (name === Constants.PAGE_DEVICE_LIST) {
      DeviceListPage()
    } else if (name === Constants.PAGE_PLAYBACK) {
      PlaybackPage()
    }
  }

  build() {
    Navigation(this.pathStack) {
      List({ space: 8 }) {
        ListItem() {
          WearableTitle('Audio Routing')
        }
        ForEach(this.items, (item: UseCaseItem) => {
          ListItem() {
            Column({ space: 4 }) {
              Text(item.title)
                .fontSize($r('app.float.font_title'))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.text_primary'))
                .textAlign(TextAlign.Center)
            }
            .alignItems(HorizontalAlign.Center)
            .width('100%')
            .padding($r('app.float.card_padding'))
            .borderRadius($r('app.float.card_radius'))
            .backgroundColor($r('app.color.card_background'))
            .onClick(() => {
              this.pathStack.pushPathByName(item.route, null);
            })
          }
        }, (item: UseCaseItem) => item.route)
      }
      .padding({
        left: $r('app.float.page_padding_horizontal'),
        right: $r('app.float.page_padding_horizontal'),
        top: $r('app.float.page_padding_top'),
        bottom: $r('app.float.page_padding_bottom')
      })
      .scrollBar(BarState.Off)
      .height('100%')
    }
    .title('Audio Routing')
    .hideTitleBar(true)
    .mode(NavigationMode.Stack)
    .navDestination(this.pageMap)
    .backgroundColor($r('app.color.page_background'))
  }
}
