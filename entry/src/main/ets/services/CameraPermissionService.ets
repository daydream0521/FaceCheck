import { abilityAccessCtrl, common, Permissions } from '@kit.AbilityKit';

export type CameraPermissionStatus = 'granted' | 'denied' | 'unavailable';

const CAMERA_PERMISSION: Permissions = 'ohos.permission.CAMERA';

export class CameraPermissionService {
  static async requestCamera(context: common.UIAbilityContext): Promise<CameraPermissionStatus> {
    try {
      const atManager = abilityAccessCtrl.createAtManager();
      const result = await atManager.requestPermissionsFromUser(context, [CAMERA_PERMISSION]);
      if (!result || result.authResults.length === 0) {
        return 'unavailable';
      }
      return result.authResults[0] === 0 ? 'granted' : 'denied';
    } catch (err) {
      return 'unavailable';
    }
  }
}
