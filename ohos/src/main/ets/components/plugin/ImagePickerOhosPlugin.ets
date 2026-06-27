import AbilityAware from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityAware';
import {
  AbilityPluginBinding
} from '@ohos/flutter_ohos/src/main/ets/embedding/engine/plugins/ability/AbilityPluginBinding';
import {
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import picker from '@ohos.file.picker';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import fs from '@ohos.file.fs';
import hilog from '@ohos.hilog';
import image from '@ohos.multimedia.image';

const TAG = 'ImagePickerOhos';
const CHANNEL_NAME = 'plugins.flutter.io/image_picker';

let moduleContext: Context | null = null;

/**
 * HarmonyOS NEXT implementation of image_picker.
 */
export default class ImagePickerOhosPlugin
  implements FlutterPlugin, MethodCallHandler, AbilityAware {
  private channel: MethodChannel | null = null;

  getUniqueClassName(): string {
    return 'ImagePickerOhosPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), CHANNEL_NAME);
    this.channel.setMethodCallHandler(this);
    hilog.info(0x0001, TAG, 'Attached to engine');
  }

  onDetachedFromEngine(binding: FlutterPluginBinding): void {
    if (this.channel != null) {
      this.channel.setMethodCallHandler(null);
      this.channel = null;
    }
    moduleContext = null;
    hilog.info(0x0001, TAG, 'Detached from engine');
  }

  onAttachedToAbility(binding: AbilityPluginBinding): void {
    moduleContext = binding.getAbility().context;
    hilog.info(0x0001, TAG, 'Attached to ability');
  }

  onDetachedFromAbility(): void {
    moduleContext = null;
    hilog.info(0x0001, TAG, 'Detached from ability');
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    hilog.info(0x0001, TAG, `onMethodCall: ${call.method}`);
    switch (call.method) {
      case 'pickImage':
        this.handlePickImage(call, result);
        break;
      case 'pickMultiImage':
        this.handlePickMultiImage(call, result);
        break;
      case 'pickVideo':
        this.handlePickVideo(call, result);
        break;
      case 'retrieve':
        result.success(null);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  private async handlePickImage(call: MethodCall, result: MethodResult): Promise<void> {
    try {
      const args: Record<string, Object> = call.args as Record<string, Object>;
      const source: number = args.source as number;

      if (source === 0) {
        // Camera
        const uri: string | null = await this.captureFromCamera();
        result.success(uri);
      } else {
        // Gallery - pick single image
        const uris: string[] = await this.pickFromGallery(1, picker.PhotoViewMIMETypes.IMAGE_TYPE);
        result.success(uris.length > 0 ? uris[0] : null);
      }
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `pickImage error: ${err.message}`);
      if (this.isUserCancel(err)) {
        result.success(null);
      } else {
        result.error('PICK_IMAGE_ERROR', err.message, null);
      }
    }
  }

  private async handlePickMultiImage(call: MethodCall, result: MethodResult): Promise<void> {
    try {
      const args: Record<string, Object> = call.args as Record<string, Object>;
      const limit: number = (args.limit as number) || 50;

      const uris: string[] = await this.pickFromGallery(limit, picker.PhotoViewMIMETypes.IMAGE_TYPE);
      result.success(uris);
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `pickMultiImage error: ${err.message}`);
      if (this.isUserCancel(err)) {
        result.success([]);
      } else {
        result.error('PICK_MULTI_IMAGE_ERROR', err.message, null);
      }
    }
  }

  private async handlePickVideo(call: MethodCall, result: MethodResult): Promise<void> {
    try {
      const args: Record<string, Object> = call.args as Record<string, Object>;
      const source: number = args.source as number;

      if (source === 0) {
        // Camera
        const uri: string | null = await this.captureVideoFromCamera();
        result.success(uri);
      } else {
        // Gallery - pick video
        const uris: string[] = await this.pickFromGallery(1, picker.PhotoViewMIMETypes.VIDEO_TYPE);
        result.success(uris.length > 0 ? uris[0] : null);
      }
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `pickVideo error: ${err.message}`);
      if (this.isUserCancel(err)) {
        result.success(null);
      } else {
        result.error('PICK_VIDEO_ERROR', err.message, null);
      }
    }
  }

  private async pickFromGallery(maxCount: number, mimeType: picker.PhotoViewMIMETypes): Promise<string[]> {
    const options: picker.PhotoSelectOptions = new picker.PhotoSelectOptions();
    options.MIMEType = mimeType;
    options.maxSelectNumber = maxCount;

    const pickerObj: picker.PhotoViewPicker = new picker.PhotoViewPicker();
    const result: picker.PhotoSelectResult = await pickerObj.select(options);

    if (!result || !result.photoUris || result.photoUris.length === 0) {
      return [];
    }

    // Copy files to cache and return local paths
    const localPaths: string[] = [];
    for (const uri of result.photoUris) {
      const localPath: string = this.copyToCache(uri);
      if (localPath.length > 0) {
        localPaths.push(localPath);
      }
    }
    return localPaths;
  }

  private async captureFromCamera(): Promise<string | null> {
    try {
      const cameraPicker: picker.CameraPhotoPicker = new picker.CameraPhotoPicker();
      const options: picker.CameraSelectOptions = new picker.CameraSelectOptions();
      options.supportedCameraTypes = [picker.CameraType.CAMERA_TYPE_PHOTO];
      options.fileSuffix = '.jpg';

      const cameraResult: picker.CameraSelectResult = await cameraPicker.select(options);

      if (!cameraResult || !cameraResult.photoUris || cameraResult.photoUris.length === 0) {
        return null;
      }

      // Copy to cache and return local path
      const uri: string = cameraResult.photoUris[0];
      const localPath: string = this.copyToCache(uri);
      return localPath.length > 0 ? localPath : null;
    } catch (e) {
      const err: Error = e as Error;
      if (this.isUserCancel(err)) {
        return null;
      }
      hilog.error(0x0001, TAG, `captureFromCamera error: ${err.message}`);
      throw err;
    }
  }

  private async captureVideoFromCamera(): Promise<string | null> {
    try {
      const cameraPicker: picker.CameraPhotoPicker = new picker.CameraPhotoPicker();
      const options: picker.CameraSelectOptions = new picker.CameraSelectOptions();
      options.supportedCameraTypes = [picker.CameraType.CAMERA_TYPE_VIDEO];
      options.fileSuffix = '.mp4';

      const cameraResult: picker.CameraSelectResult = await cameraPicker.select(options);

      if (!cameraResult || !cameraResult.photoUris || cameraResult.photoUris.length === 0) {
        return null;
      }

      // Copy to cache and return local path
      const uri: string = cameraResult.photoUris[0];
      const localPath: string = this.copyToCache(uri);
      return localPath.length > 0 ? localPath : null;
    } catch (e) {
      const err: Error = e as Error;
      if (this.isUserCancel(err)) {
        return null;
      }
      hilog.error(0x0001, TAG, `captureVideoFromCamera error: ${err.message}`);
      throw err;
    }
  }

  private copyToCache(uri: string): string {
    try {
      if (moduleContext === null) {
        hilog.warn(0x0001, TAG, 'Context not available');
        return '';
      }

      const fileName: string = this.extractFileName(uri);
      const cacheDir: string = moduleContext.cacheDir;
      const timestamp: number = Date.now();
      const safeName: string = fileName.replace(/[^a-zA-Z0-9._-]/g, '_');
      const cachePath: string = `${cacheDir}/image_picker_${timestamp}_${safeName}`;

      const sourceFile: fs.File = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      const destFile: fs.File = fs.openSync(cachePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);

      const stat: fs.Stat = fs.statSync(sourceFile.fd);
      const fileSize: number = stat.size;

      if (fileSize > 0) {
        const bufferSize: number = 1024 * 1024;
        let offset: number = 0;
        while (offset < fileSize) {
          const readSize: number = Math.min(bufferSize, fileSize - offset);
          const buf: ArrayBuffer = new ArrayBuffer(readSize);
          fs.readSync(sourceFile.fd, buf, { offset: offset, length: readSize });
          fs.writeSync(destFile.fd, buf);
          offset += readSize;
        }
      }

      fs.closeSync(sourceFile);
      fs.closeSync(destFile);

      hilog.info(0x0001, TAG, `Cached: ${cachePath} (${fileSize} bytes)`);
      return cachePath;
    } catch (e) {
      const err: Error = e as Error;
      hilog.error(0x0001, TAG, `copyToCache error: ${err.message}`);
      return '';
    }
  }

  private extractFileName(uri: string): string {
    const segments: string[] = uri.split('/');
    const last: string = segments[segments.length - 1] || 'unknown_file';
    const queryIndex: number = last.indexOf('?');
    return queryIndex >= 0 ? last.substring(0, queryIndex) : last;
  }

  private isUserCancel(err: Error): boolean {
    const msg: string = err.message.toLowerCase();
    return msg.includes('cancel') || msg.includes('abort') || msg.includes('202');
  }
}
