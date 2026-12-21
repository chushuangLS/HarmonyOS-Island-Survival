import { http } from '@kit.NetworkKit';
import { GameState } from '../model/Game';

export interface CloudSave {
  save_data: GameState;
  revision: number;
  schema_version: number;
}

interface LoginRequest {
  action: string;
  deviceId: string;
}

interface SaveRequest {
  action: string;
  expectedRevision: number;
  schemaVersion: number;
  saveData: GameState;
}

interface CloudResponse {
  access_token?: string;
  sub?: string;
  message?: string;
  data?: CloudSave | null;
}

export class CloudError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

export class Cloud {
  private token: string = '';
  playerId: string = '';
  private readonly endpoint: string =
    'https://anxious-marlin-d4g21fganff518699-1530558353.ap-shanghai.app.tcloudbase.com/island-api';

  private async request(body: string): Promise<CloudResponse> {
    const connection = http.createHttp();
    try {
      const result = await connection.request(this.endpoint, {
        method: http.RequestMethod.POST,
        header: {
          'Content-Type': 'application/json',
          'Authorization': this.token ? `Bearer ${this.token}` : ''
        },
        extraData: body,
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 15000
      });
      if (result.responseCode === 401) {
        this.token = '';
        this.playerId = '';
        throw new CloudError(401, '登录已过期，请重新登录');
      }
      if (result.responseCode === 409) {
        throw new CloudError(409, '云端已有更新，请读取云存档处理冲突');
      }
      let response: CloudResponse;
      try {
        response = JSON.parse(result.result as string) as CloudResponse;
      } catch {
        throw new Error('服务器返回内容异常，请稍后重试');
      }
      if (result.responseCode !== 200) {
        throw new CloudError(result.responseCode, response.message || `云服务请求失败（${result.responseCode}）`);
      }
      return response;
    } finally {
      connection.destroy();
    }
  }

  async login(deviceId: string): Promise<void> {
    const body: LoginRequest = { action: 'login', deviceId: deviceId };
    const response = await this.request(JSON.stringify(body));
    if (!response.access_token || !response.sub) {
      throw new Error('登录响应不完整');
    }
    this.token = response.access_token;
    this.playerId = response.sub;
  }

  async load(): Promise<CloudSave | null> {
    const response = await this.request('{"action":"load"}');
    return response.data || null;
  }

  async save(game: GameState, revision: number): Promise<CloudSave> {
    const body: SaveRequest = { action: 'save', expectedRevision: revision, schemaVersion: 4, saveData: game };
    const response = await this.request(JSON.stringify(body));
    if (!response.data) {
      throw new Error('保存结果未知，请读取云存档核对');
    }
    return response.data;
  }
}
