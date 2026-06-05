import { FaceDemoService } from './FaceDemoService';
import { FaceProfile, FaceRunMode, FaceServiceResult, VerificationMethod } from '../models/FaceCheckModels';

export interface FaceAdapter {
  enroll(studentId: string): FaceServiceResult;
  runLiveness(): FaceServiceResult;
  compare(studentId: string): FaceServiceResult;
}

class FaceMockAdapter implements FaceAdapter {
  enroll(studentId: string): FaceServiceResult {
    const result = FaceDemoService.enroll();
    return {
      success: result.success,
      message: result.message,
      method: 'cameraMock',
      profile: FaceService.createProfile(studentId, 'cameraMock')
    };
  }

  runLiveness(): FaceServiceResult {
    const result = FaceDemoService.liveness();
    return {
      success: result.success,
      message: result.message,
      method: 'cameraMock'
    };
  }

  compare(studentId: string): FaceServiceResult {
    const result = FaceDemoService.compare();
    return {
      success: result.success,
      message: result.message,
      method: 'cameraMock'
    };
  }
}

class FaceVisionAdapter implements FaceAdapter {
  enroll(studentId: string): FaceServiceResult {
    // TODO: Replace with Huawei Face Detector feature extraction.
    // Keep a deterministic fallback until the target device SDK is fully wired.
    return new FaceMockAdapter().enroll(studentId);
  }

  runLiveness(): FaceServiceResult {
    // TODO: Replace with Huawei Interactive Liveness action detection.
    return new FaceMockAdapter().runLiveness();
  }

  compare(studentId: string): FaceServiceResult {
    // TODO: Replace with Huawei Face Comparator.
    return new FaceMockAdapter().compare(studentId);
  }
}

export class FaceService {
  private static mode: FaceRunMode = 'demoSafe';

  static runMode(): FaceRunMode {
    return FaceService.mode;
  }

  static modeLabel(): string {
    return FaceService.mode === 'visionReady' ? '真实识别模式' : 'Demo 安全模式';
  }

  static useVisionReady(value: boolean): void {
    FaceService.mode = value ? 'visionReady' : 'demoSafe';
  }

  static enroll(studentId: string): FaceServiceResult {
    return FaceService.adapter().enroll(studentId);
  }

  static runLiveness(): FaceServiceResult {
    return FaceService.adapter().runLiveness();
  }

  static compare(studentId: string): FaceServiceResult {
    return FaceService.adapter().compare(studentId);
  }

  static createProfile(studentId: string, provider: VerificationMethod): FaceProfile {
    const stamp = new Date();
    const seed = `${studentId}-${stamp.getTime()}-${provider}`;
    return {
      studentId,
      templateId: `tpl-${studentId}-${stamp.getTime()}`,
      registeredAt: `${stamp.getFullYear()}-${FaceService.pad(stamp.getMonth() + 1)}-${FaceService.pad(stamp.getDate())} ${FaceService.pad(stamp.getHours())}:${FaceService.pad(stamp.getMinutes())}`,
      provider,
      qualityScore: 92,
      templateDigest: FaceService.digest(seed)
    };
  }

  private static adapter(): FaceAdapter {
    return FaceService.mode === 'visionReady' ? new FaceVisionAdapter() : new FaceMockAdapter();
  }

  private static digest(seed: string): string {
    let value = 0;
    for (let index = 0; index < seed.length; index++) {
      value = (value * 31 + seed.charCodeAt(index)) % 1000000007;
    }
    return `fc-${value}`;
  }

  private static pad(value: number): string {
    return value < 10 ? `0${value}` : `${value}`;
  }
}
