import { common } from '@kit.AbilityKit';

/**
 * Loads a raw PCM file from resources/rawfile and feeds it, looping, into AudioRenderer buffers.
 */
export class PcmLoader {
  private data: Uint8Array = new Uint8Array(0);
  private offset: number = 0;

  async load(context: common.Context, fileName: string): Promise<void> {
    this.data = await context.resourceManager.getRawFileContent(fileName);
    this.offset = 0;
  }

  /** Fills the renderer buffer completely, wrapping around to loop the sample. */
  fill(buffer: ArrayBuffer): void {
    const out = new Uint8Array(buffer);
    if (this.data.length === 0) {
      out.fill(0);
      return;
    }
    let written = 0;
    while (written < out.length) {
      const count = Math.min(this.data.length - this.offset, out.length - written);
      out.set(this.data.subarray(this.offset, this.offset + count), written);
      written += count;
      this.offset = (this.offset + count) % this.data.length;
    }
  }

  reset(): void {
    this.offset = 0;
  }
}
