import { preferences } from '@kit.ArkData';
import { util } from '@kit.ArkTS';
import { common } from '@kit.AbilityKit';
import {
  GameState, act, newGame, readGame, weight, capacity, quest, canCraft, count,
  durability, buildingLevel, supplyCount, stackCount, stackWeight, warehouseCapacity,
  groundItems, regionStock, waterStockRemaining, MAX_WATER_STOCK, isNight, morningRestHours
} from '../model/Game';
import {
  ITEMS, PLACES, RECIPES, STORIES, EVENTS, GUIDE, StackItem, PlaceDef,
  RecipeDef, ItemDef, StoryDef, EventDef, itemDef, placeDef, enemyDef
} from '../model/Content';
import { Cloud, CloudError, CloudSave } from '../service/Cloud';

interface CampBuilding {
  id: string;
  name: string;
  description: string;
  image: Resource;
  x: number;
  y: number;
  width: number;
  height: number;
}

const CAMP_BUILDINGS: CampBuilding[] = [
  { id: 'bed', name: '藤木床', description: '休息恢复体力，升级后显著提高恢复效率。', image: $r('app.media.survival_bi_3003_1'), x: 7, y: 31, width: 30, height: 20 },
  { id: 'fire', name: '营火', description: '解锁烹饪与烧制，大幅降低夜间精神损耗。', image: $r('app.media.survival_bi_3002_1'), x: 39, y: 48, width: 25, height: 20 },
  { id: 'workbench', name: '工作台', description: '制作武器与工具，二级解锁皮甲与修理工具。', image: $r('app.media.survival_bi_3000_1'), x: 66, y: 30, width: 30, height: 22 },
  { id: 'medic', name: '医药台', description: '熬制汤药，用于治疗重伤与蛇毒。', image: $r('app.media.survival_bi_3004_1'), x: 4, y: 64, width: 30, height: 20 },
  { id: 'collector', name: '集水设施', description: '收集淡水并入库，每日最多收集 2 次。', image: $rawfile('game/bi_3009_1.png'), x: 67, y: 64, width: 28, height: 19 },
  { id: 'warehouse', name: '仓库', description: '归营自动存放物资，升级可扩大仓储上限。', image: $r('app.media.survival_camp'), x: 2, y: 12, width: 22, height: 17 },
  { id: 'fence', name: '营地栅栏', description: '提供安全感，营地休息时额外恢复精神。', image: $rawfile('game/bi_3005_1.png'), x: 26, y: 11, width: 64, height: 14 }
];

interface LocalSave {
  game: GameState;
  revision: number;
  dirty: boolean;
  playerId: string;
}

// Unified Dark Wilderness Journal Palette
const BG_ROOT = '#151411';
const BG_CARD = '#211E1A';
const BG_CARD_ALT = '#2B2721';
const BG_HEADER = '#E6181613';
const BORDER_SUBTLE = '#3D372D';
const BORDER_ACCENT = '#6E5A3E';
const TEXT_PRIMARY = '#F4EBDA';
const TEXT_SECONDARY = '#C2B6A0';
const TEXT_MUTED = '#8A7F6E';
const ACCENT_EMBER = '#D98C3F';
const ACCENT_EMBER_DARK = '#A45E21';
const ACCENT_MOSS = '#6CA37A';
const ACCENT_CRIMSON = '#D4564E';
const ACCENT_SPIRIT = '#6D92B8';

@Entry
@Component
struct Index {
  @State game: GameState = newGame();
  @State page: number = 0;
  @State notice: string = '收集木材 ×6、石块 ×2，搭起第一座营火。';
  @State syncStatus: string = '本地生存 · 尚未连接云端';
  @State busy: boolean = true;
  @State initialized: boolean = false;
  @State loggedIn: boolean = false;
  @State dirty: boolean = false;
  @State revision: number = 0;
  @State canUpload: boolean = false;
  @State sessionStarted: boolean = false;
  @State selectedItem: string = 'berries';
  @State itemCategory: string = '全部';
  @State selectedPlace: string = 'forest';
  @State battleBag: boolean = false;
  @State combatAnimating: boolean = false;
  @State enemyOffset: number = 0;
  @State impactOpacity: number = 0;
  @State floatingDamage: string = '';
  @State floatingReceived: string = '';
  @State buildingSelection: string = '';
  @State departureTarget: string = '';
  @State storageTab: string = '取出';
  @State transferQuantity: string = '1';
  @State selectedStatus: string = '';
  private impactTimer: number = -1;
  private recoveryTimer: number = -1;
  private timer: number = -1;
  private contentScroller: Scroller = new Scroller();
  private cloud: Cloud = new Cloud();
  private store: preferences.Preferences | null = null;
  private playerId: string = '';
  private deviceId: string = '';

  aboutToAppear(): void {
    this.initialize();
    this.timer = setInterval(() => {
      if (this.sessionStarted && !this.busy && (this.game.journey || this.game.job)) {
        this.play('tick');
      }
    }, 450);
  }

  aboutToDisappear(): void {
    clearInterval(this.timer);
    clearTimeout(this.impactTimer);
    clearTimeout(this.recoveryTimer);
  }

  private combatFeedback(action: string): void {
    const battle = this.game.battle;
    if (!battle || (battle.phase !== 'active' && action.startsWith('use:')) || (!['attack', 'defend', 'flee'].includes(action) && !action.startsWith('use:'))) {
      return;
    }
    this.combatAnimating = true;
    this.battleBag = false;
    this.contentScroller.scrollEdge(Edge.Top);
    const received = battle.received;
    this.floatingDamage = action === 'attack' ? (battle.dealt > 0 ? '−' + battle.dealt : '落空') : '';
    this.floatingReceived = '';
    this.enemyOffset = action === 'attack' && battle.dealt > 0 ? 10 : 0;
    this.impactOpacity = 1;
    this.impactTimer = setTimeout(() => {
      this.enemyOffset = received > 0 ? -8 : 0;
      this.floatingReceived = received > 0 ? '生命 −' + received : '';
    }, action === 'attack' ? 240 : 120);
    this.recoveryTimer = setTimeout(() => {
      this.enemyOffset = 0;
      this.impactOpacity = 0;
      this.combatAnimating = false;
    }, 650);
  }

  private async initialize(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      this.store = await preferences.getPreferences(context, { name: 'island_cloud' });
      this.deviceId = await this.store.get('deviceId', '') as string;
      if (!this.deviceId) {
        this.deviceId = util.generateRandomUUID();
        await this.store.put('deviceId', this.deviceId);
        await this.store.flush();
      }
      const text = await this.store.get('survivalSave4', '') as string;
      if (text) {
        const local = JSON.parse(text) as LocalSave;
        const restored = readGame(JSON.stringify(local.game));
        if (!Number.isSafeInteger(local.revision) || local.revision < 0 ||
          typeof local.dirty !== 'boolean' || typeof local.playerId !== 'string') {
          throw new Error('本地存档信息不完整');
        }
        this.game = restored;
        this.revision = local.revision;
        this.dirty = local.dirty;
        this.playerId = local.playerId;
        this.notice = '已恢复本地进度，继续在孤岛求生。';
      }
      this.initialized = true;
      this.syncStatus = this.dirty ? '本地进度待上传' : '本地进度已就绪';
    } catch (error) {
      this.notice = `无法载入本地存档：${(error as Error).message}`;
      this.initialized = true;
    } finally {
      this.busy = false;
    }
  }

  private async persist(): Promise<void> {
    if (!this.store) {
      throw new Error('本地存储尚未就绪');
    }
    const local: LocalSave = {
      game: this.game, revision: this.revision, dirty: this.dirty, playerId: this.playerId
    };
    await this.store.put('survivalSave4', JSON.stringify(local));
    await this.store.flush();
  }

  private async play(action: string): Promise<void> {
    if (this.busy || this.combatAnimating || !this.initialized) {
      return;
    }
    this.busy = true;
    try {
      const result = act(this.game, action);
      if (result.message) { this.notice = result.message; }
      if (result.changed) {
        const arrived = this.game.journey !== null && result.game.journey === null;
        this.game = result.game;
        if (arrived) {
          this.page = 0;
          this.selectedPlace = this.game.location;
          this.contentScroller.scrollEdge(Edge.Top);
        }
        if (this.game.journey) {
          this.departureTarget = '';
          this.buildingSelection = '';
          this.page = 1;
        }
        this.combatFeedback(action);
        if (!this.game.battle) { this.battleBag = false; }
        this.dirty = true;
        this.syncStatus = '本地已保存 · 有进度待上传';
        await this.persist();
      }
    } catch (error) {
      this.syncStatus = '本地保存失败，请重试保存';
      this.notice = (error as Error).message;
    } finally {
      this.busy = false;
    }
  }

  private validateRemote(remote: CloudSave): GameState {
    if (remote.schema_version !== 4 || !Number.isSafeInteger(remote.revision) || remote.revision < 1) {
      throw new Error('云存档版本暂不支持，已保留本地进度');
    }
    return readGame(JSON.stringify(remote.save_data));
  }

  private async restoreRemote(remote: CloudSave): Promise<void> {
    this.game = this.validateRemote(remote);
    this.revision = remote.revision;
    this.playerId = this.cloud.playerId;
    this.dirty = false;
    this.canUpload = true;
    await this.persist();
    this.syncStatus = `已同步 · 云存档版本 ${this.revision}`;
    this.notice = '已恢复云端角色、背包和营地。';
  }

  private chooseProgress(remote: CloudSave): void {
    this.busy = true;
    this.getUIContext().showAlertDialog({
      title: '选择要继续的进度',
      message: `本地第 ${this.game.day} 天；云端第 ${remote.save_data.day} 天。保留本地后，可手动上传替换云端。`,
      autoCancel: false,
      primaryButton: {
        value: '保留本地',
        action: () => { this.keepLocal(remote.revision); }
      },
      secondaryButton: {
        value: '恢复云端',
        action: () => { this.acceptRemote(remote); }
      }
    });
  }

  private async keepLocal(revision: number): Promise<void> {
    try {
      this.revision = revision;
      this.playerId = this.cloud.playerId;
      this.dirty = true;
      this.canUpload = true;
      await this.persist();
      this.syncStatus = '已保留本地进度 · 可手动上传';
    } catch (error) {
      this.notice = (error as Error).message;
    } finally {
      this.busy = false;
    }
  }

  private async acceptRemote(remote: CloudSave): Promise<void> {
    try {
      await this.restoreRemote(remote);
    } catch (error) {
      this.notice = (error as Error).message;
    } finally {
      this.busy = false;
    }
  }

  private async sync(action: string): Promise<void> {
    if (this.busy || !this.initialized) {
      return;
    }
    this.busy = true;
    let choosing = false;
    try {
      if (action === 'local') {
        await this.persist();
        this.syncStatus = this.dirty ? '本地已保存 · 有进度待上传' : '本地已保存';
      } else if (action === 'save') {
        this.canUpload = false;
        const snapshot = act(this.game, 'uploaded').game;
        const remote = await this.cloud.save(snapshot, this.revision);
        this.game = snapshot;
        this.revision = remote.revision;
        this.dirty = false;
        this.canUpload = true;
        this.playerId = this.cloud.playerId;
        await this.persist();
        this.syncStatus = `上传成功 · 云存档版本 ${this.revision}`;
      } else {
        this.canUpload = false;
        if (action === 'login') {
          await this.cloud.login(this.deviceId);
          this.loggedIn = true;
        }
        let remote = await this.cloud.load();
        if (remote && remote.schema_version !== 4) {
          this.revision = remote.revision;
          this.playerId = this.cloud.playerId;
          this.canUpload = true;
          this.dirty = true;
          await this.persist();
          this.syncStatus = '旧开发版云存档已停用，可上传新进度替换';
          return;
        }
        if (remote) {
          this.validateRemote(remote);
          if (this.dirty) {
            choosing = true;
            this.chooseProgress(remote);
          } else {
            await this.restoreRemote(remote);
          }
        } else {
          this.revision = 0;
          this.playerId = this.cloud.playerId;
          this.canUpload = true;
          this.dirty = true;
          await this.persist();
          this.syncStatus = '云端暂无存档 · 可上传当前进度';
        }
      }
    } catch (error) {
      const failure = error as CloudError;
      if (failure.status === 401) {
        this.loggedIn = false;
      }
      this.syncStatus = failure.message || '云端连接失败，已切换本地模式';
      this.notice = '当前游戏进度保留在本地。';
    } finally {
      if (!choosing) {
        this.busy = false;
      }
    }
  }

  private restart(): void {
    this.getUIContext().showAlertDialog({
      title: '重新开始生存？',
      message: '本地角色、物资与区域生态将全部重置。下次上传时会替换云端存档。',
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '重新开始', action: () => { this.startNewGame(); } }
    });
  }

  private async enterGame(): Promise<void> {
    if (this.busy || !this.initialized) {
      return;
    }
    if (!this.loggedIn) {
      await this.sync('login');
    }
    this.sessionStarted = true;
    this.page = 0;
    if (!this.loggedIn) {
      this.notice = '已以离线本地模式进入孤岛，云存档可稍后在手记页同步。';
    }
  }

  private handbook(): void {
    this.getUIContext().showAlertDialog({
      title: '荒野生存法则',
      message: '1. 区域资源有限：每个探索地点均有生态承载上限，采尽后需等待次日 0:00 缓慢自然再生，请轮换探索路线。\n\n2. 真实消耗：探索消耗 14 体力，饥饿与夜间精神压力更高；深夜外出将面临更高的野兽遭遇风险。\n\n3. 营地与仓储：归营后物品自动入库，集水设施每日最多收集 2 次。合理升级仓库、床铺与工作台以应对后期挑战。',
      confirm: { value: '合上手册', action: () => {} }
    });
  }

  private async startNewGame(): Promise<void> {
    this.busy = true;
    try {
      this.game = newGame();
      this.buildingSelection = '';
      this.departureTarget = '';
      this.battleBag = false;
      this.selectedStatus = '';
      this.dirty = true;
      this.page = 0;
      this.sessionStarted = true;
      this.notice = '新的孤岛求生开始了。合理规划每一份资源。';
      await this.persist();
      this.syncStatus = '新进度已保存在本地';
    } catch (error) {
      this.notice = (error as Error).message;
    } finally {
      this.busy = false;
    }
  }

  private stockLabel(placeId: string): string {
    const stock = regionStock(this.game, placeId);
    if (stock.max === 0) { return '安全营地'; }
    if (stock.remaining === 0) { return '枯竭 0/' + stock.max; }
    if (stock.remaining * 2 <= stock.max) { return '稀疏 ' + stock.remaining + '/' + stock.max; }
    return '丰沛 ' + stock.remaining + '/' + stock.max;
  }

  private stockColor(placeId: string): string {
    const stock = regionStock(this.game, placeId);
    if (stock.max === 0) { return ACCENT_MOSS; }
    if (stock.remaining === 0) { return ACCENT_CRIMSON; }
    if (stock.remaining * 2 <= stock.max) { return ACCENT_EMBER; }
    return ACCENT_MOSS;
  }

  private canExploreCurrent(): boolean {
    if (this.busy || this.game.location === 'camp') { return false; }
    const stock = regionStock(this.game, this.game.location);
    if (stock.remaining > 0) { return true; }
    const tutorialGather = this.game.tutorial === 3 && this.game.location === 'forest';
    const training = this.game.tutorial === 13 && this.game.location === 'forest';
    const firstHunt = this.game.chapter === 1 && this.game.location === 'forest' && this.game.tutorial >= 17 && !this.game.flags.includes('firstKill');
    const guardian = this.game.location === 'wreck' && !this.game.flags.includes('wreckClear');
    const needsStoryClue = (this.game.location === 'cave' && !this.game.flags.includes('caveClue')) ||
      (this.game.location === 'ruins' && !this.game.flags.includes('ruinsClue'));
    return tutorialGather || training || firstHunt || guardian || needsStoryClue;
  }

  @Builder
  private primaryButton(label: string, enabled: () => boolean, action: () => void, danger: boolean = false) {
    Button(label)
      .width('100%')
      .height(44)
      .fontSize(15)
      .fontWeight(FontWeight.Medium)
      .fontColor(TEXT_PRIMARY)
      .backgroundColor(danger ? '#9C3B34' : ACCENT_EMBER_DARK)
      .border({ width: 1, color: danger ? '#D4564E' : ACCENT_EMBER })
      .borderRadius(10)
      .opacity(enabled() ? 1 : 0.42)
      .enabled(enabled())
      .onClick(action)
  }

  @Builder
  private secondaryButton(label: string, enabled: () => boolean, action: () => void) {
    Button(label)
      .width('100%')
      .height(40)
      .fontSize(14)
      .fontColor(TEXT_PRIMARY)
      .backgroundColor(BG_CARD_ALT)
      .border({ width: 1, color: BORDER_ACCENT })
      .borderRadius(10)
      .opacity(enabled() ? 1 : 0.42)
      .enabled(enabled())
      .onClick(action)
  }

  @Builder
  private menu() {
    Stack({ alignContent: Alignment.Top }) {
      Image($r('app.media.survival_login')).width('100%').height('100%').objectFit(ImageFit.Cover)
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#5512100C', 0.0], ['#9915130F', 0.45], ['#EE14120E', 1.0]]
        })
      Column() {
        Row() {
          Text('HARDCORE SURVIVAL').fontSize(11).fontColor('#C8B48E').letterSpacing(2)
          Blank()
          Text('生存法则')
            .fontSize(13)
            .fontColor(TEXT_PRIMARY)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor('#661E1B16')
            .border({ width: 1, color: BORDER_ACCENT })
            .borderRadius(14)
            .onClick(() => { this.handbook(); })
        }.width('100%').margin({ top: 18 })

        Image($r('app.media.survival_logo')).width('82%').height(120).objectFit(ImageFit.Contain)
          .margin({ top: 48 })

        Row({ space: 14 }) {
          Divider().width(34).color('#9A8B70')
          Text('孤  岛  求  生').fontSize(20).fontColor('#EDE2CC').letterSpacing(8).fontWeight(FontWeight.Medium)
          Divider().width(34).color('#9A8B70')
        }.justifyContent(FlexAlign.Center).margin({ top: 4 })

        Text('生态有限 · 精打细算 · 活到归途')
          .fontSize(12)
          .fontColor('#B8AA92')
          .letterSpacing(2)
          .margin({ top: 10 })

        Blank()

        Column({ space: 12 }) {
          Row({ space: 6 }) {
            Column().width(7).height(7).borderRadius(4).backgroundColor(this.loggedIn ? ACCENT_MOSS : ACCENT_EMBER)
            Text(this.busy ? '正在初始化存档…' : this.loggedIn ? '云存档已连接' : '支持离线本地生存 · 随时同步云端')
              .fontSize(12)
              .fontColor(TEXT_SECONDARY)
          }.justifyContent(FlexAlign.Center)

          this.primaryButton('继续当前旅程', () => !this.busy && this.initialized, () => { this.enterGame(); })
          this.secondaryButton('开启全新生存', () => !this.busy && this.initialized, () => { this.restart(); })

          Row({ space: 12 }) {
            Text('快速本地进入')
              .fontSize(13)
              .fontColor(TEXT_SECONDARY)
              .padding({ left: 14, right: 14, top: 8, bottom: 8 })
              .backgroundColor('#6624211C')
              .border({ width: 1, color: BORDER_SUBTLE })
              .borderRadius(8)
              .enabled(!this.busy && this.initialized)
              .onClick(() => { this.sessionStarted = true; this.page = 0; })
            Text('手记与云存档')
              .fontSize(13)
              .fontColor(TEXT_SECONDARY)
              .padding({ left: 14, right: 14, top: 8, bottom: 8 })
              .backgroundColor('#6624211C')
              .border({ width: 1, color: BORDER_SUBTLE })
              .borderRadius(8)
              .enabled(!this.busy && this.initialized)
              .onClick(() => { this.sessionStarted = true; this.page = 3; })
          }.justifyContent(FlexAlign.Center).margin({ top: 4 })

          Text(this.syncStatus)
            .fontSize(11)
            .fontColor(TEXT_MUTED)
            .textAlign(TextAlign.Center)
            .maxLines(2)
        }
        .width('100%')
        .padding(18)
        .backgroundColor('#CC1B1915')
        .border({ width: 1, color: BORDER_SUBTLE })
        .borderRadius(16)
        .margin({ bottom: 26 })
      }
      .padding({ left: 20, right: 20, top: 20, bottom: 16 })
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(BG_ROOT)
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM, SafeAreaEdge.START, SafeAreaEdge.END])
  }

  @Builder
  private meter(icon: Resource, label: string, value: () => number, barColor: string) {
    Row({ space: 7 }) {
      Image(icon).width(20).height(20).objectFit(ImageFit.Contain)
      Column({ space: 3 }) {
        Row() {
          Text(label).fontSize(11).fontColor(TEXT_SECONDARY)
          Blank()
          Text(`${value()}`)
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(value() < 25 ? ACCENT_CRIMSON : TEXT_PRIMARY)
        }.width('100%')
        Progress({ value: value(), total: 100, type: ProgressType.Linear })
          .color(value() < 25 ? ACCENT_CRIMSON : barColor)
          .backgroundColor('#353028')
          .style({ strokeWidth: 5 })
          .width('100%')
      }.layoutWeight(1)
    }
    .layoutWeight(1)
    .padding({ left: 8, right: 8, top: 5, bottom: 5 })
    .backgroundColor('#9924211C')
    .border({ width: 1, color: value() < 25 ? '#88D4564E' : BORDER_SUBTLE })
    .borderRadius(8)
    .onClick(() => { this.selectedStatus = label; })
  }

  @Builder
  private header() {
    Column({ space: 8 }) {
      Row({ space: 10 }) {
        Image($r('app.media.survival_portrait'))
          .width(38)
          .height(44)
          .objectFit(ImageFit.Cover)
          .borderRadius(8)
          .border({ width: 1.5, color: ACCENT_EMBER })
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text(`第 ${this.game.day} 天`).fontSize(17).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
            Text(`${this.game.hour.toString().padStart(2, '0')}:00`)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(ACCENT_EMBER)
            Text(isNight(this.game.hour) ? '深夜' : '白昼')
              .fontSize(10)
              .fontColor(isNight(this.game.hour) ? '#B9D0F2' : '#FFE3B0')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor(isNight(this.game.hour) ? '#442C4775' : '#44B87828')
              .borderRadius(6)
            if (this.game.poison > 0) {
              Text('中毒 ' + this.game.poison + 'h')
                .fontSize(10)
                .fontColor('#FFB6B0')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .backgroundColor('#77A8322A')
                .borderRadius(6)
            }
            Blank()
            Text('菜单')
              .fontSize(11)
              .fontColor(TEXT_SECONDARY)
              .padding({ left: 9, right: 9, top: 4, bottom: 4 })
              .backgroundColor(BG_CARD_ALT)
              .border({ width: 1, color: BORDER_SUBTLE })
              .borderRadius(8)
              .enabled(!this.busy)
              .onClick(() => { this.sessionStarted = false; })
          }.width('100%')

          Row({ space: 8 }) {
            Text(placeDef(this.game.location).name)
              .fontSize(12)
              .fontColor(TEXT_PRIMARY)
              .fontWeight(FontWeight.Medium)
            if (this.game.location !== 'camp') {
              Text(this.stockLabel(this.game.location))
                .fontSize(11)
                .fontColor(this.stockColor(this.game.location))
            } else if (this.game.campfire) {
              Text('营火燃起')
                .fontSize(11)
                .fontColor(ACCENT_EMBER)
            }
            Blank()
            Text(`负重 ${weight(this.game).toFixed(0)}/${capacity(this.game)}`)
              .fontSize(11)
              .fontColor(TEXT_MUTED)
          }.width('100%')
        }.layoutWeight(1)
      }.width('100%')

      Row({ space: 8 }) {
        this.meter($r('app.media.survival_icon_state_life'), '生命', () => this.game.health, ACCENT_CRIMSON)
        this.meter($r('app.media.survival_icon_state_hunger'), '饱食', () => this.game.hunger, ACCENT_EMBER)
      }
      Row({ space: 8 }) {
        this.meter($r('app.media.survival_icon_state_mental'), '精神', () => this.game.spirit, ACCENT_SPIRIT)
        this.meter($r('app.media.survival_icon_state_sleepy'), '体力', () => this.game.stamina, ACCENT_MOSS)
      }
    }
    .padding({ left: 12, right: 12, top: 14, bottom: 10 })
    .width('100%')
    .backgroundColor(BG_HEADER)
    .border({ width: { bottom: 1 }, color: BORDER_SUBTLE })
  }

  private navigate(page: number): void {
    this.page = page;
    this.departureTarget = '';
    this.buildingSelection = '';
    this.contentScroller.scrollEdge(Edge.Top);
    if (this.game.battle) { this.battleBag = page === 2; }
    this.play('visit:' + page);
  }

  private showBattleBag(show: boolean): void {
    this.battleBag = show;
    this.contentScroller.scrollEdge(Edge.Top);
  }

  private scene(): string {
    const id = this.game.location === 'lake' ? 'coast' : this.game.location;
    return 'resource://RAWFILE/game/' + id + '.jpg';
  }

  private routeX(): string {
    const route = this.game.journey;
    if (!route) { return placeDef(this.game.location).x + '%'; }
    return (placeDef(route.from).x + (placeDef(route.to).x - placeDef(route.from).x) * route.step / route.total) + '%';
  }

  private routeY(): string {
    const route = this.game.journey;
    if (!route) { return placeDef(this.game.location).y + '%'; }
    return (placeDef(route.from).y + (placeDef(route.to).y - placeDef(route.from).y) * route.step / route.total) + '%';
  }

  private requestTravel(): void {
    if (this.selectedPlace === this.game.location) {
      this.notice = '当前已在：' + placeDef(this.game.location).name;
      this.navigate(0);
      return;
    }
    if (this.game.location === 'camp') {
      this.departureTarget = this.selectedPlace;
      this.storageTab = '取出';
    } else {
      this.play('travel:' + this.selectedPlace);
    }
  }

  private itemImage(id: string): string {
    return 'resource://RAWFILE/game/' + itemDef(id).icon;
  }

  private facilityImage(building: CampBuilding): Resource {
    const level = buildingLevel(this.game, building.id);
    if (building.id === 'bed' && level >= 2) { return $rawfile('game/bi_3003_2.png'); }
    if (building.id === 'workbench' && level >= 2) { return $rawfile('game/bi_3000_2.png'); }
    if (building.id === 'warehouse') {
      return level >= 3 ? $rawfile('game/warehouse3.svg') : $rawfile('game/warehouse2.svg');
    }
    return building.image;
  }

  @Builder
  private camp() {
    Stack({ alignContent: Alignment.TopStart }) {
      // Dynamic night ambiance overlay
      if (isNight(this.game.hour)) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#6E091020')
          .hitTestBehavior(HitTestMode.None)
      }
      // Campfire warm ambient glow when lit
      if (this.game.campfire) {
        Column()
          .width(170)
          .height(170)
          .borderRadius(85)
          .backgroundColor(isNight(this.game.hour) ? '#44FF9838' : '#22FFA040')
          .position({ x: '29%', y: '41%' })
          .hitTestBehavior(HitTestMode.None)
      }

      // Camp facility hotspots
      ForEach(CAMP_BUILDINGS, (building: CampBuilding) => {
        Column({ space: 2 }) {
          if (building.id === 'warehouse' && buildingLevel(this.game, building.id) < 2) {
            Blank().layoutWeight(1)
          } else {
            Image(this.facilityImage(building))
              .width('100%')
              .layoutWeight(1)
              .objectFit(ImageFit.Contain)
              .opacity(buildingLevel(this.game, building.id) > 0 ? 1 : 0.38)
          }
          Row({ space: 4 }) {
            Text(building.name).fontSize(11).fontColor(TEXT_PRIMARY).fontWeight(FontWeight.Medium).maxLines(1)
            Text(buildingLevel(this.game, building.id) > 0 ? 'Lv.' + buildingLevel(this.game, building.id) : '未建')
              .fontSize(9)
              .fontColor(buildingLevel(this.game, building.id) > 0 ? ACCENT_EMBER : TEXT_MUTED)
          }
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('#D91A1815')
          .border({ width: 1, color: buildingLevel(this.game, building.id) > 0 ? BORDER_ACCENT : BORDER_SUBTLE })
          .borderRadius(10)
        }
        .width(building.width + '%')
        .height(building.height + '%')
        .position({ x: building.x + '%', y: building.y + '%' })
        .onClick(() => { this.buildingSelection = building.id; })
      }, (building: CampBuilding) => building.id)

      // Camp quick info chips (top-right)
      Column({ space: 6 }) {
        Text(`仓库 ${stackWeight(this.game.warehouse).toFixed(0)}/${warehouseCapacity(this.game)}`)
          .fontSize(11)
          .fontColor(TEXT_PRIMARY)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor('#CC1B1916')
          .border({ width: 1, color: BORDER_SUBTLE })
          .borderRadius(10)
          .onClick(() => { this.buildingSelection = 'warehouse'; })
        if (buildingLevel(this.game, 'collector') > 0) {
          Text(`今日集水 ${waterStockRemaining(this.game)}/${MAX_WATER_STOCK}`)
            .fontSize(11)
            .fontColor(waterStockRemaining(this.game) > 0 ? ACCENT_SPIRIT : TEXT_MUTED)
            .padding({ left: 10, right: 10, top: 5, bottom: 5 })
            .backgroundColor('#CC1B1916')
            .border({ width: 1, color: BORDER_SUBTLE })
            .borderRadius(10)
            .onClick(() => { this.buildingSelection = 'collector'; })
        }
      }.position({ x: '68%', y: '2%' }).alignItems(HorizontalAlign.End)

      // Tutorial pill
      if (this.game.tutorial < GUIDE.length) {
        Row({ space: 6 }) {
          Column().width(6).height(6).borderRadius(3).backgroundColor(ACCENT_EMBER)
          Text('引导 · ' + GUIDE[this.game.tutorial].title)
            .fontSize(12)
            .fontColor(TEXT_PRIMARY)
        }
        .padding({ left: 10, right: 12, top: 7, bottom: 7 })
        .backgroundColor('#E0201C16')
        .border({ width: 1, color: ACCENT_EMBER })
        .borderRadius(12)
        .position({ x: '3%', y: '2%' })
        .onClick(() => { this.navigate(GUIDE[this.game.tutorial].page); this.play('guideNext'); })
      }

      // Facility modal sheet
      if (this.buildingSelection) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#88000000')
          .onClick(() => { this.buildingSelection = ''; })
        Column({ space: 10 }) {
          Row() {
            Column({ space: 2 }) {
              Text(CAMP_BUILDINGS.find((b: CampBuilding) => b.id === this.buildingSelection)?.name || '')
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(TEXT_PRIMARY)
              Text(buildingLevel(this.game, this.buildingSelection) > 0 ? '当前等级 Lv.' + buildingLevel(this.game, this.buildingSelection) : '尚未建造')
                .fontSize(11)
                .fontColor(ACCENT_EMBER)
            }.alignItems(HorizontalAlign.Start)
            Blank()
            Text('关闭')
              .fontSize(13)
              .fontColor(TEXT_SECONDARY)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .backgroundColor(BG_CARD_ALT)
              .border({ width: 1, color: BORDER_SUBTLE })
              .borderRadius(8)
              .onClick(() => { this.buildingSelection = ''; })
          }.width('100%')
          Divider().color(BORDER_SUBTLE)
          Scroll() { this.facilityPanel() }.layoutWeight(1).width('100%').align(Alignment.Top)
        }
        .padding(16)
        .width('94%')
        .height('80%')
        .backgroundColor('#F51C1A16')
        .border({ width: 1, color: BORDER_ACCENT })
        .borderRadius(16)
        .position({ x: '3%', y: '7%' })
      }
    }.width('100%').layoutWeight(1)
  }

  @Builder
  private facilityPanel() {
    Column({ space: 12 }) {
      Text(CAMP_BUILDINGS.find((b: CampBuilding) => b.id === this.buildingSelection)?.description || '')
        .fontSize(13)
        .fontColor(TEXT_SECONDARY)
        .width('100%')

      if (buildingLevel(this.game, this.buildingSelection) > 0) {
        if (this.buildingSelection === 'bed') {
          Column({ space: 8 }) {
            Text('小憩 4 小时 · 消耗 12 饱食，恢复体力与精神').fontSize(12).fontColor(TEXT_SECONDARY).width('100%')
            this.primaryButton('休息 4 小时', () => !this.busy && !this.game.job, () => { this.play('rest'); })
            Text(`睡至清晨 06:00 · 共 ${morningRestHours(this.game.hour)} 小时 · 最多消耗 ${morningRestHours(this.game.hour) * 3} 饱食`)
              .fontSize(12).fontColor(TEXT_SECONDARY).width('100%').margin({ top: 4 })
            this.secondaryButton('休息到次日早晨', () => !this.busy && !this.game.job, () => { this.confirmMorning(); })
          }
          .padding(12)
          .width('100%')
          .backgroundColor(BG_CARD)
          .border({ width: 1, color: BORDER_SUBTLE })
          .borderRadius(12)
        }
        if (this.buildingSelection === 'collector') {
          Column({ space: 8 }) {
            Row() {
              Text('今日可收集次数').fontSize(13).fontColor(TEXT_SECONDARY)
              Blank()
              Text(`${waterStockRemaining(this.game)} / ${MAX_WATER_STOCK}`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor(waterStockRemaining(this.game) > 0 ? ACCENT_SPIRIT : ACCENT_CRIMSON)
            }.width('100%')
            Text(supplyCount(this.game, 'waterBottle') > 0 ? '已持有水壶：每次收集淡水 ×2（耗时 1h，体力 -4）' : '无水壶：每次收集淡水 ×1（耗时 1h，体力 -4）')
              .fontSize(12).fontColor(TEXT_MUTED).width('100%')
            this.primaryButton(
              waterStockRemaining(this.game) > 0 ? '收集饮水并入库' : '今日集水已达上限',
              () => !this.busy && !this.game.job && waterStockRemaining(this.game) > 0,
              () => { this.play('collectWater'); }
            )
          }
          .padding(12)
          .width('100%')
          .backgroundColor(BG_CARD)
          .border({ width: 1, color: BORDER_SUBTLE })
          .borderRadius(12)
        }
        if (this.buildingSelection === 'warehouse') { this.storage() }
        if (this.game.job) {
          Column({ space: 6 }) {
            Text('正在' + (RECIPES.find((r: RecipeDef) => r.id === this.game.job?.recipeId)?.name || '制作'))
              .fontSize(13).fontColor(ACCENT_EMBER).fontWeight(FontWeight.Medium)
            Progress({ value: this.game.job.step, total: this.game.job.total })
              .width('100%').color(ACCENT_EMBER).backgroundColor('#353028')
          }
          .padding(12)
          .width('100%')
          .backgroundColor(BG_CARD)
          .border({ width: 1, color: BORDER_ACCENT })
          .borderRadius(10)
        }
      }

      ForEach(RECIPES.filter((recipe: RecipeDef) => recipe.station === this.buildingSelection &&
        (recipe.building ? buildingLevel(this.game, recipe.building) + 1 === recipe.level : buildingLevel(this.game, recipe.station) >= recipe.stationLevel)), (recipe: RecipeDef) => {
        Column({ space: 8 }) {
          Row() {
            Text(recipe.name + (recipe.output ? ' ×' + recipe.amount : ''))
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(TEXT_PRIMARY)
            Blank()
            Text(`耗时 ${recipe.hours}h`).fontSize(11).fontColor(TEXT_MUTED)
          }.width('100%')
          Text(recipe.desc).fontSize(12).fontColor(TEXT_SECONDARY).width('100%')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(recipe.costs, (cost: StackItem) => {
              Text(`${itemDef(cost.id).name} ${supplyCount(this.game, cost.id)}/${cost.count}`)
                .fontSize(11)
                .fontColor(supplyCount(this.game, cost.id) >= cost.count ? ACCENT_MOSS : ACCENT_CRIMSON)
                .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                .margin({ right: 6, bottom: 6 })
                .backgroundColor(BG_CARD_ALT)
                .border({ width: 1, color: supplyCount(this.game, cost.id) >= cost.count ? '#446CA37A' : '#55D4564E' })
                .borderRadius(6)
            }, (cost: StackItem) => cost.id)
          }.width('100%')
          if (canCraft(this.game, recipe)) {
            Text(canCraft(this.game, recipe)).fontSize(11).fontColor(ACCENT_CRIMSON).width('100%')
          }
          this.primaryButton(
            recipe.building ? '建造 / 升级' : recipe.station === 'fire' ? '烹饪 / 烧制' : '开始制作',
            () => !this.busy && !this.game.job && canCraft(this.game, recipe) === '',
            () => { this.play('craft:' + recipe.id + ':' + this.buildingSelection); }
          )
        }
        .padding(12)
        .width('100%')
        .backgroundColor(BG_CARD)
        .border({ width: 1, color: BORDER_SUBTLE })
        .borderRadius(12)
      }, (recipe: RecipeDef) => recipe.id)
    }.width('100%')
  }

  private confirmMorning(): void {
    const hours = morningRestHours(this.game.hour);
    this.getUIContext().showAlertDialog({
      title: '休息到次日 06:00',
      message: `将休息 ${hours} 小时，消耗最多 ${hours * 3} 饱食。饥饿归零或中毒仍会持续损失生命。`,
      primaryButton: { value: '取消', action: () => {} },
      secondaryButton: { value: '开始休息', action: () => { this.play('restMorning'); } }
    });
  }

  @Builder
  private region() {
    Column({ space: 12 }) {
      // Hero Scene Card
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(this.scene()).width('100%').height(210).objectFit(ImageFit.Cover)
        if (isNight(this.game.hour)) {
          Column().width('100%').height(210).backgroundColor('#66091020')
        }
        Column()
          .width('100%')
          .height(110)
          .linearGradient({
            angle: 180,
            colors: [['#00151411', 0.0], ['#E6151411', 1.0]]
          })
        Column({ space: 4 }) {
          Text(placeDef(this.game.location).name)
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(TEXT_PRIMARY)
          Text(placeDef(this.game.location).desc)
            .fontSize(12)
            .fontColor(TEXT_SECONDARY)
        }.padding(14).alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height(210)
      .borderRadius(14)
      .clip(true)
      .border({ width: 1, color: BORDER_SUBTLE })

      // Regional Resource Abundance Card
      Column({ space: 8 }) {
        Row() {
          Text('区域生态余量').fontSize(13).fontColor(TEXT_SECONDARY)
          Blank()
          Text(this.stockLabel(this.game.location))
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.stockColor(this.game.location))
        }.width('100%')
        Progress({
          value: regionStock(this.game, this.game.location).remaining,
          total: Math.max(1, regionStock(this.game, this.game.location).max),
          type: ProgressType.Linear
        })
          .width('100%')
          .color(this.stockColor(this.game.location))
          .backgroundColor('#353028')
          .style({ strokeWidth: 6 })
        Text('每次采集消耗 1 份生态余量，每日 0:00 自然缓慢再生 +1（不超过上限）。')
          .fontSize(11)
          .fontColor(TEXT_MUTED)
          .width('100%')
      }
      .padding(12)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)

      // Night warning banner
      if (isNight(this.game.hour)) {
        Row({ space: 8 }) {
          Text('夜幕警示').fontSize(11).fontWeight(FontWeight.Bold).fontColor('#FFB6B0')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 }).backgroundColor('#66A8322A').borderRadius(4)
          Text('夜间探索额外耗神 -3，野兽遭遇概率上升至 50%。')
            .fontSize(12).fontColor('#E8C4BE').layoutWeight(1)
        }
        .padding(10)
        .width('100%')
        .backgroundColor('#33201828')
        .border({ width: 1, color: '#665D4B7A' })
        .borderRadius(10)
      }

      // Action buttons
      this.primaryButton(
        this.canExploreCurrent() ? '探索与采集 · 消耗 14 体力' : '此地资源已枯竭 · 请等待次日再生',
        () => this.canExploreCurrent(),
        () => { this.play('explore'); }
      )

      Row({ space: 10 }) {
        Column() {
          this.secondaryButton('原地歇息 (2h)', () => !this.busy, () => { this.play('catchBreath'); })
        }.layoutWeight(1)
        Column() {
          this.secondaryButton('返回营地', () => !this.busy, () => { this.play('travel:camp'); })
        }.layoutWeight(1)
      }.width('100%')

      if (this.game.location === 'wreck') {
        Column({ space: 8 }) {
          Text('沉船逃生准备').fontSize(14).fontWeight(FontWeight.Bold).fontColor(ACCENT_EMBER).width('100%')
          this.primaryButton('修复逃生船', () => !this.busy, () => { this.play('repairBoat'); })
          this.secondaryButton('升帆启航离岛', () => !this.busy, () => { this.play('escape'); })
        }
        .padding(12)
        .width('100%')
        .backgroundColor(BG_CARD)
        .border({ width: 1, color: BORDER_ACCENT })
        .borderRadius(12)
      }

      this.localCache()
    }.width('100%').padding(12)
  }

  @Builder
  private localCache() {
    if (groundItems(this.game).length > 0) {
      Column({ space: 8 }) {
        Row() {
          Text('当地暂存物资').fontSize(15).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Blank()
          Text('离开后仍会保留').fontSize(11).fontColor(TEXT_MUTED)
        }.width('100%')
        this.secondaryButton('一键收取可携带物品', () => !this.busy, () => { this.play('pickupAll'); })
        ForEach(groundItems(this.game), (stack: StackItem) => {
          Row({ space: 8 }) {
            Image(this.itemImage(stack.id)).width(34).height(34).objectFit(ImageFit.Contain)
            Text(itemDef(stack.id).name + ' ×' + stackCount(groundItems(this.game), stack.id))
              .fontSize(14).fontColor(TEXT_PRIMARY).layoutWeight(1)
            Button('取1').fontSize(12).height(30).backgroundColor(BG_CARD_ALT).fontColor(TEXT_PRIMARY)
              .border({ width: 1, color: BORDER_SUBTLE })
              .onClick(() => { this.play('pickup:' + stack.id + ':1'); })
            Button('全取').fontSize(12).height(30).backgroundColor(ACCENT_EMBER_DARK).fontColor(TEXT_PRIMARY)
              .onClick(() => { this.play('pickup:' + stack.id + ':' + stackCount(groundItems(this.game), stack.id)); })
          }.width('100%').padding(8).backgroundColor(BG_CARD_ALT).borderRadius(8).enabled(!this.busy)
        }, (stack: StackItem) => stack.id)
      }
      .padding(12)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)
    }
  }

  @Builder
  private storage() {
    Column({ space: 10 }) {
      Row() {
        Text(`仓库 ${stackWeight(this.game.warehouse).toFixed(1)}/${warehouseCapacity(this.game)}`)
          .fontSize(12).fontColor(ACCENT_EMBER)
        Blank()
        Text(`随身行囊 ${weight(this.game).toFixed(1)}/${capacity(this.game)}`)
          .fontSize(12).fontColor(TEXT_SECONDARY)
      }.width('100%')

      Row({ space: 10 }) {
        Text('从仓库取出')
          .fontSize(13)
          .fontColor(this.storageTab === '取出' ? TEXT_PRIMARY : TEXT_MUTED)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor(this.storageTab === '取出' ? ACCENT_EMBER_DARK : BG_CARD_ALT)
          .borderRadius(8)
          .onClick(() => { this.storageTab = '取出'; })
        Text('存入仓库')
          .fontSize(13)
          .fontColor(this.storageTab === '存放' ? TEXT_PRIMARY : TEXT_MUTED)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor(this.storageTab === '存放' ? ACCENT_EMBER_DARK : BG_CARD_ALT)
          .borderRadius(8)
          .onClick(() => { this.storageTab = '存放'; })
        Blank()
        Text('全部入库')
          .fontSize(12)
          .fontColor(ACCENT_EMBER)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .backgroundColor(BG_CARD_ALT)
          .border({ width: 1, color: BORDER_ACCENT })
          .borderRadius(8)
          .onClick(() => { this.play('depositAll'); })
      }.width('100%')

      Row({ space: 8 }) {
        Text('单次转移数量').fontSize(12).fontColor(TEXT_SECONDARY)
        TextInput({ text: this.transferQuantity })
          .type(InputType.Number)
          .width(72)
          .height(34)
          .fontColor(TEXT_PRIMARY)
          .backgroundColor(BG_CARD_ALT)
          .border({ width: 1, color: BORDER_SUBTLE })
          .borderRadius(8)
          .onChange((value: string) => { this.transferQuantity = value; })
      }.width('100%')

      ForEach(this.storageTab === '取出' ? this.game.warehouse : this.game.inventory, (stack: StackItem) => {
        Column({ space: 6 }) {
          Row({ space: 8 }) {
            Image(this.itemImage(stack.id)).width(36).height(36).objectFit(ImageFit.Contain)
            Text(itemDef(stack.id).name + ' ×' + (this.storageTab === '取出' ? stackCount(this.game.warehouse, stack.id) : count(this.game, stack.id)))
              .fontSize(14).fontColor(TEXT_PRIMARY).layoutWeight(1)
            if (!this.departureTarget && (itemDef(stack.id).food > 0 || itemDef(stack.id).heal > 0)) {
              Button('使用').fontSize(12).height(30).backgroundColor('#3C5742').fontColor(TEXT_PRIMARY)
                .onClick(() => { this.play('use:' + stack.id); })
            }
          }.width('100%')
          Row({ space: 8 }) {
            Button(this.storageTab === '取出' ? '取出' : '存放').fontSize(12).height(30).backgroundColor(BG_CARD_ALT)
              .fontColor(TEXT_PRIMARY).border({ width: 1, color: BORDER_SUBTLE })
              .onClick(() => { this.play((this.storageTab === '取出' ? 'withdraw:' : 'deposit:') + stack.id + ':' + this.transferQuantity); })
            Button('全部').fontSize(12).height(30).backgroundColor(ACCENT_EMBER_DARK).fontColor(TEXT_PRIMARY)
              .onClick(() => { this.play((this.storageTab === '取出' ? 'withdraw:' : 'deposit:') + stack.id + ':' + (this.storageTab === '取出' ? stackCount(this.game.warehouse, stack.id) : count(this.game, stack.id))); })
          }
        }
        .padding(10)
        .width('100%')
        .backgroundColor(BG_CARD)
        .border({ width: 1, color: BORDER_SUBTLE })
        .borderRadius(10)
      }, (stack: StackItem) => stack.id)

      if (!this.departureTarget) { this.localCache() }
    }.width('100%').enabled(!this.busy)
  }

  @Builder
  private departure() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Text('整装出发 · ' + placeDef(this.departureTarget).name)
          .fontSize(20).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
        Text('当前装备：' + this.gearStatus(this.game.weapon) + ' / ' + this.gearStatus(this.game.armor))
          .fontSize(12).fontColor(TEXT_SECONDARY)
      }
      .padding(12)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_ACCENT })
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)

      Row({ space: 10 }) {
        Column() {
          this.secondaryButton('沿用上次配置', () => !this.busy, () => { this.play('packLast'); })
        }.layoutWeight(1)
        Column() {
          this.secondaryButton('取消返回', () => !this.busy, () => { this.departureTarget = ''; })
        }.layoutWeight(1)
      }.width('100%')

      this.primaryButton('确认行囊并出发', () => !this.busy, () => { this.play('travel:' + this.departureTarget); })
      this.storage()
    }.width('100%').padding(12)
  }

  @Builder
  private map() {
    Column({ space: 12 }) {
      Stack({ alignContent: Alignment.TopStart }) {
        Image($r('app.media.survival_map')).width('100%').height(320).objectFit(ImageFit.Fill)
        if (isNight(this.game.hour)) {
          Column().width('100%').height(320).backgroundColor('#44091020').hitTestBehavior(HitTestMode.None)
        }
        ForEach(PLACES, (place: PlaceDef) => {
          Row({ space: 4 }) {
            if (place.id !== 'camp' && this.game.chapter >= place.chapter) {
              Column().width(6).height(6).borderRadius(3).backgroundColor(this.stockColor(place.id))
            }
            Text(place.name)
              .fontSize(11)
              .fontWeight(this.selectedPlace === place.id ? FontWeight.Bold : FontWeight.Normal)
              .fontColor(this.selectedPlace === place.id ? TEXT_PRIMARY : '#EFE6D4')
          }
          .padding({ left: 7, right: 7, top: 4, bottom: 4 })
          .backgroundColor(this.selectedPlace === place.id ? ACCENT_EMBER_DARK : '#CC1D1A16')
          .border({ width: 1, color: this.selectedPlace === place.id ? ACCENT_EMBER : BORDER_SUBTLE })
          .borderRadius(8)
          .position({ x: place.x + '%', y: place.y + '%' })
          .opacity(this.game.chapter >= place.chapter ? 1 : 0.35)
          .onClick(() => { this.selectedPlace = place.id; })
        }, (place: PlaceDef) => place.id)

        Image($r('app.media.survival_portrait'))
          .width(26)
          .height(30)
          .objectFit(ImageFit.Cover)
          .border({ width: 2, color: ACCENT_EMBER })
          .borderRadius(6)
          .position({ x: this.routeX(), y: this.routeY() })
          .translate({ x: -8, y: -30 })
          .animation({ duration: 400, curve: Curve.Linear })
      }
      .width('100%')
      .height(320)
      .borderRadius(14)
      .clip(true)
      .border({ width: 1, color: BORDER_ACCENT })

      // Selected destination detail card
      Column({ space: 8 }) {
        Row() {
          Text(placeDef(this.selectedPlace).name)
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Blank()
          Text(this.stockLabel(this.selectedPlace))
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.stockColor(this.selectedPlace))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor(BG_CARD_ALT)
            .borderRadius(6)
        }.width('100%')

        Text(placeDef(this.selectedPlace).desc).fontSize(13).fontColor(TEXT_SECONDARY).width('100%')

        Row({ space: 12 }) {
          Text(`耗时 ${placeDef(this.selectedPlace).hours} 小时`).fontSize(12).fontColor(TEXT_MUTED)
          Text(`消耗 ${placeDef(this.selectedPlace).stamina} 体力`).fontSize(12).fontColor(TEXT_MUTED)
          if (this.game.chapter < placeDef(this.selectedPlace).chapter) {
            Text('需推进主线解锁').fontSize(12).fontColor(ACCENT_CRIMSON)
          }
        }.width('100%')

        if (this.game.journey) {
          Column({ space: 6 }) {
            Text('正在前往 ' + placeDef(this.game.journey.to).name + '…')
              .fontSize(14).fontColor(ACCENT_EMBER).fontWeight(FontWeight.Medium)
            Progress({ value: this.game.journey.step, total: this.game.journey.total })
              .width('100%').color(ACCENT_EMBER).backgroundColor('#353028')
          }.width('100%').padding({ top: 4 })
        } else {
          this.primaryButton(
            this.selectedPlace === this.game.location ? '进入当前区域' : '移动到此区域',
            () => !this.busy && this.game.chapter >= placeDef(this.selectedPlace).chapter,
            () => { this.requestTravel(); }
          )
        }
      }
      .padding(14)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)
    }.width('100%').padding(12)
  }

  private visibleItems(): StackItem[] {
    return ITEMS.filter((item: ItemDef) => supplyCount(this.game, item.id) > 0)
      .map((item: ItemDef) => ({ id: item.id, count: supplyCount(this.game, item.id) } as StackItem));
  }

  @Builder
  private bag() {
    Column({ space: 12 }) {
      Column({ space: 4 }) {
        Row() {
          Text(this.game.location === 'camp' ? '营地与行囊物资' : '随身行囊')
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Blank()
          Text(`负重 ${weight(this.game).toFixed(1)}/${capacity(this.game)}`)
            .fontSize(12).fontColor(ACCENT_EMBER)
        }.width('100%')
        Row() {
          Text('武器：' + (this.game.weapon ? itemDef(this.game.weapon).name : '徒手') +
            ' · 防具：' + (this.game.armor ? itemDef(this.game.armor).name : '无'))
            .fontSize(12).fontColor(TEXT_SECONDARY)
          Blank()
          if (this.game.location === 'camp') {
            Text(`仓库 ${stackWeight(this.game.warehouse).toFixed(0)}/${warehouseCapacity(this.game)}`)
              .fontSize(12).fontColor(TEXT_MUTED)
          }
        }.width('100%')
      }
      .padding(12)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)

      Row({ space: 6 }) {
        ForEach(['全部', '材料', '食物', '药品', '武器', '防具'], (category: string) => {
          Text(category)
            .fontSize(12)
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .fontColor(this.itemCategory === category ? TEXT_PRIMARY : TEXT_SECONDARY)
            .backgroundColor(this.itemCategory === category ? ACCENT_EMBER_DARK : BG_CARD)
            .border({ width: 1, color: this.itemCategory === category ? ACCENT_EMBER : BORDER_SUBTLE })
            .borderRadius(8)
            .onClick(() => { this.itemCategory = category; })
        })
      }.width('100%')

      Grid() {
        ForEach(this.visibleItems().filter((stack: StackItem) => this.itemCategory === '全部' ||
          itemDef(stack.id).kind === this.itemCategory), (stack: StackItem) => {
          GridItem() {
            Column({ space: 4 }) {
              Image(this.itemImage(stack.id)).width(46).height(42).objectFit(ImageFit.Contain)
              Text(itemDef(stack.id).name).fontSize(11).fontColor(TEXT_PRIMARY).maxLines(1)
              Text('×' + supplyCount(this.game, stack.id)).fontSize(11).fontColor(ACCENT_EMBER).fontWeight(FontWeight.Bold)
            }
            .width('100%')
            .height(92)
            .padding(6)
            .backgroundColor(this.selectedItem === stack.id ? '#362D20' : BG_CARD)
            .border({ width: this.selectedItem === stack.id ? 1.5 : 1, color: this.selectedItem === stack.id ? ACCENT_EMBER : BORDER_SUBTLE })
            .borderRadius(10)
            .onClick(() => { this.selectedItem = stack.id; })
          }
        }, (stack: StackItem) => stack.id)
      }
      .columnsTemplate('1fr 1fr 1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .height(Math.max(100, Math.ceil(this.visibleItems().filter((stack: StackItem) =>
        this.itemCategory === '全部' || itemDef(stack.id).kind === this.itemCategory).length / 4) * 100))

      // Selected Item Detail Card
      Column({ space: 8 }) {
        Row() {
          Text(itemDef(this.selectedItem).name).fontSize(18).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Blank()
          Text(`单重 ${itemDef(this.selectedItem).weight}`).fontSize(12).fontColor(TEXT_MUTED)
        }.width('100%')
        Text(itemDef(this.selectedItem).desc).fontSize(13).lineHeight(20).fontColor(TEXT_SECONDARY).width('100%')
        Text('随身 ' + count(this.game, this.selectedItem) +
          (this.game.location === 'camp' ? ' · 仓库 ' + stackCount(this.game.warehouse, this.selectedItem) : ''))
          .fontSize(12).fontColor(TEXT_MUTED).width('100%')
        if (itemDef(this.selectedItem).durability > 0) {
          Text(`耐久 ${durability(this.game, this.selectedItem)}/${itemDef(this.selectedItem).durability} · 攻击 +${itemDef(this.selectedItem).attack} · 防御 +${itemDef(this.selectedItem).defense}`)
            .fontSize(12).fontColor(ACCENT_EMBER).width('100%')
        }
        if (itemDef(this.selectedItem).food > 0 || itemDef(this.selectedItem).heal > 0) {
          Text(`饱食 +${itemDef(this.selectedItem).food} · 生命 +${itemDef(this.selectedItem).heal}`)
            .fontSize(12).fontColor(ACCENT_MOSS).width('100%')
        }
        Row({ space: 10 }) {
          if (itemDef(this.selectedItem).food > 0 || itemDef(this.selectedItem).heal > 0) {
            Button('使用').fontSize(13).height(36).backgroundColor('#3C5742').fontColor(TEXT_PRIMARY).layoutWeight(1)
              .onClick(() => { this.play('use:' + this.selectedItem); })
          }
          Button('放在当地').fontSize(13).height(36).backgroundColor(BG_CARD_ALT).fontColor(TEXT_PRIMARY)
            .border({ width: 1, color: BORDER_SUBTLE }).layoutWeight(1)
            .enabled(count(this.game, this.selectedItem) > 0)
            .onClick(() => { this.play('drop:' + this.selectedItem); })
        }.width('100%').enabled(!this.busy && !this.combatAnimating && supplyCount(this.game, this.selectedItem) > 0)

        if (this.game.location === 'camp') {
          Row({ space: 8 }) {
            TextInput({ text: this.transferQuantity }).type(InputType.Number).width(68).height(36)
              .fontColor(TEXT_PRIMARY).backgroundColor(BG_CARD_ALT).border({ width: 1, color: BORDER_SUBTLE }).borderRadius(8)
              .onChange((value: string) => { this.transferQuantity = value; })
            Button('取到行囊').fontSize(12).height(36).backgroundColor(BG_CARD_ALT).fontColor(TEXT_PRIMARY)
              .border({ width: 1, color: BORDER_SUBTLE }).layoutWeight(1)
              .enabled(!this.busy && stackCount(this.game.warehouse, this.selectedItem) > 0)
              .onClick(() => { this.play('withdraw:' + this.selectedItem + ':' + this.transferQuantity); })
            Button('存入仓库').fontSize(12).height(36).backgroundColor(ACCENT_EMBER_DARK).fontColor(TEXT_PRIMARY).layoutWeight(1)
              .enabled(!this.busy && count(this.game, this.selectedItem) > 0)
              .onClick(() => { this.play('deposit:' + this.selectedItem + ':' + this.transferQuantity); })
          }.width('100%')
        }
      }
      .padding(14)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)
    }.width('100%').padding(12)
  }

  private slotItem(slot: string): string { return slot === 'weapon' ? this.game.weapon : this.game.armor; }

  @Builder
  private equipmentSlot(label: string, slot: string) {
    Column({ space: 8 }) {
      Text(label).fontSize(12).fontColor(ACCENT_EMBER).fontWeight(FontWeight.Medium)
      if (this.slotItem(slot)) {
        Image(this.itemImage(this.slotItem(slot))).width(66).height(58).objectFit(ImageFit.Contain)
        Text(itemDef(this.slotItem(slot)).name).fontSize(15).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
        Text('耐久 ' + durability(this.game, this.slotItem(slot)) + '/' + itemDef(this.slotItem(slot)).durability)
          .fontSize(11).fontColor(TEXT_SECONDARY)
        Progress({ value: durability(this.game, this.slotItem(slot)), total: itemDef(this.slotItem(slot)).durability })
          .width('85%').color(ACCENT_EMBER).backgroundColor('#353028')
        Button('卸下').fontSize(12).height(30).backgroundColor(BG_CARD_ALT).fontColor(TEXT_PRIMARY)
          .border({ width: 1, color: BORDER_SUBTLE }).enabled(!this.busy)
          .onClick(() => { this.play('unequip:' + slot); })
      } else {
        Blank()
        Text('空装备位').fontSize(14).fontColor(TEXT_MUTED)
        Blank()
      }
    }
    .padding(12)
    .layoutWeight(1)
    .height(205)
    .backgroundColor(BG_CARD)
    .border({ width: 1, color: BORDER_ACCENT })
    .borderRadius(12)
  }

  @Builder
  private equipment() {
    Column({ space: 14 }) {
      Row({ space: 14 }) {
        Image($r('app.media.survival_portrait')).width(86).height(102).objectFit(ImageFit.Cover)
          .borderRadius(12).border({ width: 1.5, color: ACCENT_EMBER })
        Column({ space: 6 }) {
          Text('幸存者武装').fontSize(20).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Text(`攻击力  ${5 + (this.game.weapon ? itemDef(this.game.weapon).attack : 0)}`)
            .fontSize(14).fontColor(ACCENT_EMBER)
          Text(`防御力  ${this.game.armor ? itemDef(this.game.armor).defense : 0}`)
            .fontSize(14).fontColor(ACCENT_MOSS)
          Text(`随身负重  ${weight(this.game).toFixed(1)} / ${capacity(this.game)}`)
            .fontSize(12).fontColor(TEXT_SECONDARY)
        }.alignItems(HorizontalAlign.Start)
      }
      .padding(14)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)

      Row({ space: 10 }) {
        this.equipmentSlot('主手武器', 'weapon')
        this.equipmentSlot('护身防具', 'armor')
      }.width('100%')

      Text(this.game.location === 'camp' ? '可装备物品 · 行囊与仓库' : '可装备物品 · 随身行囊')
        .fontSize(14).fontColor(TEXT_SECONDARY).width('100%')

      ForEach(ITEMS.filter((item: ItemDef) => ['武器', '防具'].includes(item.kind) && supplyCount(this.game, item.id) > 0), (item: ItemDef) => {
        Row({ space: 10 }) {
          Image(this.itemImage(item.id)).width(48).height(44).objectFit(ImageFit.Contain)
          Column({ space: 4 }) {
            Text(item.name).fontSize(15).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
            Text(`攻击 +${item.attack} · 防御 +${item.defense} · 耐久 ${durability(this.game, item.id)}/${item.durability}`)
              .fontSize(12).fontColor(TEXT_SECONDARY)
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Button('装备').fontSize(13).height(34).backgroundColor(ACCENT_EMBER_DARK).fontColor(TEXT_PRIMARY)
            .enabled(!this.busy).onClick(() => { this.play('equip:' + item.id); })
        }
        .padding(10)
        .width('100%')
        .backgroundColor(BG_CARD)
        .border({ width: 1, color: BORDER_SUBTLE })
        .borderRadius(10)
      }, (item: ItemDef) => item.id)
    }.width('100%').padding(12)
  }

  @Builder
  private notebook() {
    Column({ space: 12 }) {
      Column({ space: 8 }) {
        Text('当前目标').fontSize(12).fontColor(ACCENT_EMBER).fontWeight(FontWeight.Medium)
        Text(quest(this.game)).fontSize(16).fontColor(TEXT_PRIMARY).lineHeight(24).fontWeight(FontWeight.Medium)
      }
      .padding(14)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_ACCENT })
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)

      Column({ space: 8 }) {
        Text('云端同步与辅助').fontSize(13).fontColor(TEXT_SECONDARY).width('100%')
        Text(this.syncStatus).fontSize(12).fontColor(TEXT_MUTED).width('100%')
        Row({ space: 8 }) {
          Column() {
            this.primaryButton(this.loggedIn ? '上传云存档' : '连接云存档',
              () => !this.busy && (!this.loggedIn || this.canUpload),
              () => { this.sync(this.loggedIn ? 'save' : 'login'); })
          }.layoutWeight(1)
          Column() {
            this.secondaryButton('读取云存档', () => !this.busy && this.loggedIn, () => { this.sync('load'); })
          }.layoutWeight(1)
        }.width('100%')
        this.secondaryButton('重新开启新手引导', () => !this.busy, () => { this.play('guideReplay'); })
      }
      .padding(14)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)

      Column({ space: 6 }) {
        Text('荒野手记').fontSize(15).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY).width('100%').margin({ bottom: 4 })
        ForEach(this.game.journal, (line: string, index: number) => {
          Text(line)
            .fontSize(13)
            .fontColor(index === 0 ? TEXT_PRIMARY : TEXT_SECONDARY)
            .lineHeight(20)
            .width('100%')
            .padding({ top: 7, bottom: 7 })
            .border({ width: { bottom: 1 }, color: BORDER_SUBTLE })
        }, (line: string, index: number) => index + line)
      }
      .padding(14)
      .width('100%')
      .backgroundColor(BG_CARD)
      .border({ width: 1, color: BORDER_SUBTLE })
      .borderRadius(12)
    }.width('100%').padding(12)
  }

  private gearStatus(id: string): string {
    return id ? itemDef(id).name + ' ' + durability(this.game, id) + '/' + itemDef(id).durability : '未装备';
  }

  @Builder
  private encounter() {
    if (this.game.battle) {
      Column({ space: 12 }) {
        Row() {
          Text(this.game.battle.training ? '战斗教学' : '野外遭遇')
            .fontSize(12)
            .fontColor(ACCENT_EMBER)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor('#44D98C3F')
            .borderRadius(6)
          Blank()
          Text('第 ' + this.game.battle.round + ' 回合').fontSize(13).fontColor(TEXT_SECONDARY)
        }.width('100%')

        Stack({ alignContent: Alignment.Center }) {
          Image('resource://RAWFILE/game/' + this.game.battle.enemyId + '.jpg')
            .width('100%').height(195).objectFit(ImageFit.Cover)
            .translate({ x: this.enemyOffset }).animation({ duration: 150, curve: Curve.EaseOut })
          Column()
            .width('100%').height(195)
            .linearGradient({ angle: 180, colors: [['#22000000', 0.0], ['#CC151411', 1.0]] })
          Text(enemyDef(this.game.battle.enemyId).name)
            .fontSize(24).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
            .position({ x: 14, y: 152 })
          Text(this.floatingDamage)
            .fontSize(36).fontWeight(FontWeight.Bold).fontColor('#FF6359')
            .opacity(this.impactOpacity).translate({ y: -36 * this.impactOpacity })
            .animation({ duration: 350, curve: Curve.EaseOut })
          Text(this.floatingReceived)
            .fontSize(18).fontWeight(FontWeight.Bold).fontColor('#FF8E85')
            .opacity(this.impactOpacity).position({ x: 14, y: 12 })
        }
        .width('100%')
        .height(195)
        .borderRadius(14)
        .clip(true)
        .border({ width: 1, color: '#88D4564E' })

        Column({ space: 6 }) {
          Row() {
            Text(`敌方生命 ${this.game.battle.health}/${this.game.battle.maxHealth}`)
              .fontSize(14).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
            Blank()
            Text(`攻 ${enemyDef(this.game.battle.enemyId).attack} · 防 ${enemyDef(this.game.battle.enemyId).defense}`)
              .fontSize(12).fontColor(TEXT_SECONDARY)
          }.width('100%')
          Progress({ value: this.game.battle.health, total: this.game.battle.maxHealth })
            .width('100%').color(ACCENT_CRIMSON).backgroundColor('#353028')
            .style({ strokeWidth: 7 }).animation({ duration: 250 })
          Text(enemyDef(this.game.battle.enemyId).desc).fontSize(12).fontColor(TEXT_MUTED).width('100%')
        }
        .padding(12).width('100%').backgroundColor(BG_CARD).border({ width: 1, color: BORDER_SUBTLE }).borderRadius(12)

        Column({ space: 4 }) {
          Text('武器：' + this.gearStatus(this.game.weapon) + (this.game.weapon === 'bow' ? ' · 箭矢 ' + count(this.game, 'arrows') : ''))
            .fontSize(12).fontColor(TEXT_PRIMARY).width('100%')
          Text('防具：' + this.gearStatus(this.game.armor)).fontSize(12).fontColor(TEXT_SECONDARY).width('100%')
          Text('汤药 ×' + count(this.game, 'medicine') + ' · 绷带 ×' + count(this.game, 'bandage'))
            .fontSize(12).fontColor(ACCENT_MOSS).width('100%')
          if (this.game.poison > 0) {
            Text('中毒中（剩余 ' + this.game.poison + ' 小时），可用药草或汤药解毒')
              .fontSize(12).fontColor(ACCENT_CRIMSON).width('100%')
          }
        }
        .padding(10).width('100%').backgroundColor(BG_CARD).border({ width: 1, color: BORDER_SUBTLE }).borderRadius(10)

        if (this.game.tutorial >= 14 && this.game.tutorial <= 16) {
          Text(GUIDE[this.game.tutorial].text)
            .fontSize(12).fontColor(ACCENT_EMBER).padding(10).width('100%')
            .backgroundColor('#33D98C3F').borderRadius(8)
        }

        if (this.game.battle.phase === 'victory') {
          Column({ space: 10 }) {
            Text('战斗胜利').fontSize(22).fontWeight(FontWeight.Bold).fontColor(ACCENT_MOSS)
            if (!this.game.battle.training) {
              Text(enemyDef(this.game.battle.enemyId).loot.map((stack: StackItem) => itemDef(stack.id).name + ' ×' + stack.count).join('  '))
                .fontSize(13).fontColor(TEXT_PRIMARY)
            }
            this.primaryButton('收取可携带的战利品', () => !this.busy && !this.combatAnimating, () => { this.play('claim'); })
            this.secondaryButton('留在当地并结束', () => !this.busy && !this.combatAnimating, () => { this.play('leaveLoot'); })
          }
          .padding(14).width('100%').backgroundColor(BG_CARD).border({ width: 1, color: ACCENT_MOSS }).borderRadius(12)
        } else {
          Row({ space: 10 }) {
            Column() {
              this.primaryButton('攻击', () => !this.busy && !this.combatAnimating, () => { this.play('attack'); }, true)
            }.layoutWeight(1)
            Column() {
              this.secondaryButton('防御', () => !this.busy && !this.combatAnimating, () => { this.play('defend'); })
            }.layoutWeight(1)
          }.width('100%')
          Row({ space: 10 }) {
            Column() {
              this.secondaryButton('服用汤药',
                () => !this.busy && !this.combatAnimating && supplyCount(this.game, 'medicine') > 0,
                () => { this.play('use:medicine'); })
            }.layoutWeight(1)
            Column() {
              this.secondaryButton('撤退', () => !this.busy && !this.combatAnimating, () => { this.play('flee'); })
            }.layoutWeight(1)
          }.width('100%')
        }

        this.secondaryButton('打开战斗行囊', () => !this.busy && !this.combatAnimating, () => { this.showBattleBag(!this.battleBag); })

        Text(this.game.battle.log.slice(0, 4).join('\n'))
          .fontSize(12).lineHeight(20).fontColor(TEXT_SECONDARY).width('100%').padding(12)
          .backgroundColor(BG_CARD).border({ width: 1, color: BORDER_SUBTLE }).borderRadius(10)
      }.padding(12).width('100%')
    }
  }

  @Builder
  private narrative() {
    if (this.game.story) {
      Column({ space: 16 }) {
        ForEach(STORIES.filter((story: StoryDef) => story.id === this.game.story), (story: StoryDef) => {
          Text(story.title).fontSize(24).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Text(story.speaker).fontSize(13).fontColor(ACCENT_EMBER)
          Text(story.lines[this.game.storyLine])
            .fontSize(17).lineHeight(30).fontColor(TEXT_PRIMARY).padding(16).width('100%')
            .backgroundColor(BG_CARD).border({ width: 1, color: BORDER_ACCENT }).borderRadius(12)
          if (this.game.storyLine < story.lines.length - 1) {
            this.primaryButton('继续', () => !this.busy, () => { this.play('storyNext'); })
          } else {
            ForEach(story.choices, (choice: string, index: number) => {
              this.primaryButton(choice, () => !this.busy, () => { this.play('storyChoice:' + index); })
            })
          }
        })
      }.padding(18).width('100%')
    } else if (this.game.pendingEvent) {
      ForEach(EVENTS.filter((event: EventDef) => event.id === this.game.pendingEvent), (event: EventDef) => {
        Column({ space: 16 }) {
          Text('荒野事件').fontSize(12).fontColor(ACCENT_EMBER)
          Text(event.title).fontSize(24).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Text(event.text)
            .fontSize(16).lineHeight(28).fontColor(TEXT_PRIMARY).padding(16).width('100%')
            .backgroundColor(BG_CARD).border({ width: 1, color: BORDER_ACCENT }).borderRadius(12)
          ForEach(event.choices, (choice: string, index: number) => {
            this.primaryButton(choice, () => !this.busy, () => { this.play('eventChoice:' + index); })
          })
        }.padding(18).width('100%')
      })
    }
  }

  private statusItems(): ItemDef[] {
    return ITEMS.filter((item: ItemDef) => supplyCount(this.game, item.id) > 0 &&
      (this.selectedStatus === '生命' ? item.heal > 0 : this.selectedStatus === '饱食' ? item.food > 0 :
        this.selectedStatus === '精神' ? item.spirit > 0 : false));
  }

  private statusValue(): number {
    return this.selectedStatus === '生命' ? this.game.health : this.selectedStatus === '饱食' ? this.game.hunger :
      this.selectedStatus === '精神' ? this.game.spirit : this.game.stamina;
  }

  @Builder
  private statusPanel() {
    Stack() {
      Column().width('100%').height('100%').backgroundColor('#99000000').onClick(() => { this.selectedStatus = ''; })
      Column({ space: 12 }) {
        Row() {
          Text(this.selectedStatus + ' ' + this.statusValue() + '/100')
            .fontSize(20).fontWeight(FontWeight.Bold).fontColor(TEXT_PRIMARY)
          Blank()
          Text('关闭')
            .fontSize(13).fontColor(TEXT_SECONDARY)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .backgroundColor(BG_CARD_ALT).borderRadius(8)
            .onClick(() => { this.selectedStatus = ''; })
        }.width('100%')
        Divider().color(BORDER_SUBTLE)
        Scroll() {
          Column({ space: 10 }) {
            if (this.selectedStatus === '体力') {
              if (this.game.location === 'camp') {
                this.primaryButton('休息 4 小时', () => !this.busy && !this.game.battle && !this.game.job && !this.game.journey,
                  () => { this.play('rest'); })
                this.secondaryButton('休息到次日早晨', () => !this.busy && !this.game.battle && !this.game.job && !this.game.journey,
                  () => { this.confirmMorning(); })
              } else {
                this.primaryButton('原地歇息 2 小时', () => !this.busy && !this.game.battle && !this.game.journey,
                  () => { this.play('catchBreath'); })
              }
            } else {
              if (this.statusItems().length === 0) {
                Text('当前没有可用的对应补给').fontSize(14).fontColor(TEXT_MUTED).padding(20)
              }
              ForEach(this.statusItems(), (item: ItemDef) => {
                Row({ space: 10 }) {
                  Image(this.itemImage(item.id)).width(42).height(40).objectFit(ImageFit.Contain)
                  Column({ space: 3 }) {
                    Text(item.name + ' ×' + supplyCount(this.game, item.id)).fontSize(15).fontColor(TEXT_PRIMARY)
                    Text(`生命 +${item.heal} · 饱食 +${item.food} · 精神 +${item.spirit}`).fontSize(11).fontColor(ACCENT_MOSS)
                    if (this.game.location === 'camp') {
                      Text(`随身 ${count(this.game, item.id)} · 仓库 ${stackCount(this.game.warehouse, item.id)}`)
                        .fontSize(11).fontColor(TEXT_MUTED)
                    }
                  }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                  Button('使用').fontSize(12).height(32).backgroundColor('#3C5742').fontColor(TEXT_PRIMARY)
                    .enabled(!this.busy && !this.combatAnimating && !this.game.job && !this.game.journey && !this.game.ending)
                    .onClick(() => { this.play('use:' + item.id); })
                }
                .padding(10).width('100%').backgroundColor(BG_CARD).border({ width: 1, color: BORDER_SUBTLE }).borderRadius(10)
              }, (item: ItemDef) => item.id)
            }
          }.width('100%')
        }.layoutWeight(1).width('100%').align(Alignment.Top)
      }
      .width('92%')
      .height('56%')
      .padding(16)
      .backgroundColor('#F51C1A16')
      .border({ width: 1, color: BORDER_ACCENT })
      .borderRadius(16)
    }.width('100%').height('100%')
  }

  build() {
    Stack() {
      if (!this.sessionStarted) {
        this.menu()
      } else {
        if (this.game.location === 'camp') {
          Image($r('app.media.survival_camp')).width('100%').height('100%').objectFit(ImageFit.Cover)
        }
        Column() {
          this.header()
          if (this.page === 0 && this.game.location === 'camp' && !this.game.story && !this.game.pendingEvent && !this.game.battle && !this.game.ending && !this.departureTarget) {
            this.camp()
          } else {
            Scroll(this.contentScroller) {
              Column({ space: 8 }) {
                if (this.game.health <= 0 || this.game.ending) {
                  Column({ space: 14 }) {
                    Text(this.game.ending === 'escaped' ? '终于，驶向归途' : '孤岛生存结束')
                      .fontSize(26).fontWeight(FontWeight.Bold)
                      .fontColor(this.game.ending === 'escaped' ? ACCENT_MOSS : ACCENT_CRIMSON)
                    Text(this.game.journal[0] || '').fontSize(14).fontColor(TEXT_SECONDARY).lineHeight(22)
                    this.primaryButton('重新开始旅程', () => !this.busy, () => { this.restart(); })
                  }
                  .padding(24).margin(14).width('92%').backgroundColor(BG_CARD)
                  .border({ width: 1, color: BORDER_ACCENT }).borderRadius(14)
                } else if (this.game.story || this.game.pendingEvent) {
                  this.narrative()
                } else if (this.game.battle) {
                  if (this.battleBag) {
                    Column() {
                      this.secondaryButton('返回战斗', () => !this.busy && !this.combatAnimating, () => { this.showBattleBag(false); })
                    }.padding({ left: 12, right: 12, top: 10 }).width('100%')
                    this.bag()
                  } else {
                    this.encounter()
                  }
                } else {
                  if (this.game.tutorial < GUIDE.length) {
                    Column({ space: 6 }) {
                      Text('新手引导 · ' + GUIDE[this.game.tutorial].title)
                        .fontSize(14).fontWeight(FontWeight.Bold).fontColor(ACCENT_EMBER)
                      Text(GUIDE[this.game.tutorial].text).fontSize(12).fontColor(TEXT_PRIMARY).lineHeight(18)
                      Row({ space: 16 }) {
                        Text('前往目标').fontSize(12).fontColor(ACCENT_EMBER).onClick(() => { this.navigate(GUIDE[this.game.tutorial].page); })
                        Text('下一步').fontSize(12).fontColor(TEXT_PRIMARY).onClick(() => { this.play('guideNext'); })
                        Text('跳过').fontSize(12).fontColor(TEXT_MUTED).onClick(() => { this.play('guideSkip'); })
                      }.padding({ top: 4 }).enabled(!this.busy)
                    }
                    .padding(12).margin({ left: 12, right: 12, top: 8 }).width('94%')
                    .backgroundColor('#E6252019').border({ width: 1, color: BORDER_ACCENT }).borderRadius(10)
                    .alignItems(HorizontalAlign.Start)
                  }
                  if (this.departureTarget) { this.departure() }
                  else if (this.page === 0) { this.region() }
                  else if (this.page === 1) { this.map() }
                  else if (this.page === 2) { this.bag() }
                  else if (this.page === 4) { this.equipment() }
                  else { this.notebook() }
                }
              }.width('100%')
            }.layoutWeight(1).width('100%').align(Alignment.Top)
          }

          // Live event ticker bar
          Row({ space: 6 }) {
            Column().width(6).height(6).borderRadius(3).backgroundColor(ACCENT_EMBER)
            Text(this.notice)
              .fontSize(12)
              .fontColor(TEXT_PRIMARY)
              .maxLines(2)
              .layoutWeight(1)
          }
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .width('100%')
          .backgroundColor('#EE1C1A16')
          .border({ width: { top: 1 }, color: BORDER_SUBTLE })

          // Bottom Navigation Bar
          Row() {
            ForEach(['场景', '地图', '行囊', '手记', '装备'], (label: string, index: number) => {
              Column({ space: 4 }) {
                Column()
                  .width(24)
                  .height(2.5)
                  .borderRadius(2)
                  .backgroundColor(this.page === index ? ACCENT_EMBER : '#00000000')
                Text(label)
                  .fontSize(14)
                  .fontWeight(this.page === index ? FontWeight.Bold : FontWeight.Normal)
                  .fontColor(this.page === index ? TEXT_PRIMARY : TEXT_MUTED)
              }
              .layoutWeight(1)
              .padding({ top: 10, bottom: 16 })
              .backgroundColor(this.page === index ? '#26221C' : '#161411')
              .onClick(() => { this.navigate(index); })
            })
          }
          .width('100%')
          .border({ width: { top: 1 }, color: BORDER_SUBTLE })
          .enabled(!this.busy)
        }
        .width('100%')
        .height('100%')
        .backgroundColor(this.game.location === 'camp' && this.page === 0 ? '#00000000' : BG_ROOT)
      }
      if (this.sessionStarted && this.selectedStatus) { this.statusPanel() }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(BG_ROOT)
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM, SafeAreaEdge.START, SafeAreaEdge.END])
  }
}
