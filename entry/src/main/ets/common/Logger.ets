import { hilog } from '@kit.PerformanceAnalysisKit';

/**
 * Thin wrapper around hilog so every log line shares one domain and tag.
 */
class Logger {
  private domain: number = 0xF0A0;
  private prefix: string = 'AudioRouting';
  private format: string = '%{public}s';

  debug(...args: string[]): void {
    hilog.debug(this.domain, this.prefix, this.format, args.join(' '));
  }

  info(...args: string[]): void {
    hilog.info(this.domain, this.prefix, this.format, args.join(' '));
  }

  warn(...args: string[]): void {
    hilog.warn(this.domain, this.prefix, this.format, args.join(' '));
  }

  error(...args: string[]): void {
    hilog.error(this.domain, this.prefix, this.format, args.join(' '));
  }
}

export default new Logger();
