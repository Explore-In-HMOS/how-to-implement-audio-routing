import { audio } from '@kit.AudioKit';
import { DeviceTypeUtil } from './DeviceTypeUtil';

/** One event log line with a stable, unique id for ForEach keys. */
export interface LogEntry {
  id: number;
  text: string;
}

let nextLogId: number = 0;

/** Prepends a timestamped line and keeps the log bounded (shorter on wearables). */
export function appendLog(logs: LogEntry[], message: string): LogEntry[] {
  const time = new Date().toTimeString().substring(0, 8);
  const entry: LogEntry = { id: nextLogId++, text: `${time}  ${message}` };
  return [entry].concat(logs).slice(0, 20);
}
/** Wearables hide the title bar, so pages draw their own centered title. */
@Builder
export function WearableTitle(text: string) {
    Text(text)
      .fontSize($r('app.float.font_title'))
      .fontWeight(FontWeight.Bold)
      .fontColor($r('app.color.text_primary'))
      .textAlign(TextAlign.Center)
      .maxLines(2)
      .width('100%')
}

@Builder
export function SectionTitle(text: string) {
  Text(text)
    .fontSize($r('app.float.font_label'))
    .fontWeight(FontWeight.Medium)
    .fontColor($r('app.color.text_secondary'))
    .textAlign(TextAlign.Center)
    .width('100%')
    .margin({ top: 4 })
}

/** Explanatory text; hidden on wearables to save space. */
@Builder
export function HintText(text: string) {
    Text(text)
      .fontSize($r('app.float.font_caption'))
      .fontColor($r('app.color.text_secondary'))
      .width('100%')
}

/** Short text that matters on every device. */
@Builder
export function NoticeText(text: string) {
  Text(text)
    .fontSize($r('app.float.font_caption'))
    .fontColor($r('app.color.text_secondary'))
    .textAlign(TextAlign.Center)
    .width('100%')
}

/** One audio device row: icon, label and detail line. */
@Component
export struct DeviceCard {
  @Prop deviceType: audio.DeviceType = audio.DeviceType.INVALID;
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop highlighted: boolean = false;

  build() {
    Row({ space: 8 }) {
      Image(DeviceTypeUtil.getIcon(this.deviceType))
        .width($r('app.float.icon_size'))
        .height($r('app.float.icon_size'))
        .fillColor(this.highlighted ? $r('app.color.on_brand') : $r('app.color.brand'))
      Column({ space: 2 }) {
        Text(this.title)
          .fontSize($r('app.float.font_body'))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.highlighted ? $r('app.color.on_brand') : $r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize($r('app.float.font_caption'))
            .fontColor(this.highlighted ? $r('app.color.on_brand_secondary') : $r('app.color.text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding($r('app.float.card_padding'))
    .borderRadius($r('app.float.card_radius'))
    .backgroundColor(this.highlighted ? $r('app.color.brand') : $r('app.color.card_background'))
  }
}

/** Recent routing events. */
@Component
export struct EventLogView {
  @Prop logs: LogEntry[] = [];

  build() {
    Column({ space: 4 }) {
      Text('Event log')
        .fontSize($r('app.float.font_label'))
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))
      if (this.logs.length === 0) {
        Text('No events yet')
          .fontSize($r('app.float.font_caption'))
          .fontColor($r('app.color.text_secondary'))
      } else {
        ForEach(this.logs, (log: LogEntry) => {
          Text(log.text)
            .fontSize($r('app.float.font_log'))
            .fontFamily('monospace')
            .fontColor($r('app.color.text_primary'))
            .width('100%')
        }, (log: LogEntry) => log.id.toString())
      }
    }
    .alignItems(HorizontalAlign.Center)
    .width('100%')
    .padding($r('app.float.card_padding'))
    .borderRadius($r('app.float.card_radius'))
    .backgroundColor($r('app.color.card_background'))
  }
}

/**
 * Shared look of primary buttons, sized per device by float resources.
 * A modifier (not a @Builder) so state-driven labels and enabled flags keep refreshing.
 */
export class PrimaryButtonModifier implements AttributeModifier<ButtonAttribute> {
  applyNormalAttribute(instance: ButtonAttribute): void {
    instance
      .width('100%')
      .height($r('app.float.button_height'))
      .fontSize($r('app.float.font_body'))
      .backgroundColor($r('app.color.brand'))
      .fontColor($r('app.color.on_brand'))
  }
}

export const PRIMARY_BUTTON: PrimaryButtonModifier = new PrimaryButtonModifier();