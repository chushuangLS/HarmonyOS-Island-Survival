import { ITEMS, PLACES, ENEMIES, RECIPES, STORIES, EVENTS, GUIDE,
  StackItem, ItemDef, RecipeDef, itemDef, placeDef, enemyDef, recipeDef } from './Content';

export interface RegionCache { place: string; items: StackItem[]; }
export interface RegionStock { place: string; remaining: number; max: number; }
export interface Building { id: string; level: number; }
export interface GearWear { id: string; remaining: number; }
export interface Journey { from: string; to: string; step: number; total: number; }
export interface CraftJob { recipeId: string; step: number; total: number; }
export interface Battle {
  enemyId: string; health: number; maxHealth: number; round: number;
  phase: string; training: boolean; log: string[]; dealt: number; received: number;
}
export interface GameState {
  format: number; day: number; hour: number; health: number; hunger: number;
  spirit: number; stamina: number; campfire: boolean; inventory: StackItem[]; warehouse: StackItem[]; ground: RegionCache[]; loadout: StackItem[];
  journal: string[]; location: string; discovered: string[]; visits: string[];
  kills: string[]; buildings: Building[]; weapon: string; armor: string;
  wear: GearWear[]; chapter: number; flags: string[]; tutorial: number;
  story: string; storyLine: number; pendingEvent: string; seenEvents: string[];
  journey: Journey | null; job: CraftJob | null; battle: Battle | null;
  ending: string; poison: number; explorationCount: number; battleCount: number; craftCount: number;
  regionStocks?: RegionStock[]; waterStock?: number;
}
export interface GameActionResult { game: GameState; message: string; changed: boolean; }

export const MAX_WATER_STOCK: number = 2;

export function regionMaxStock(placeId: string): number {
  switch (placeId) {
    case 'forest': return 4;
    case 'coast': return 4;
    case 'thicket': return 4;
    case 'lake': return 3;
    case 'hills': return 3;
    case 'cave': return 3;
    case 'ruins': return 2;
    case 'wreck': return 2;
    default: return 0;
  }
}

function defaultRegionStocks(): RegionStock[] {
  const stocks: RegionStock[] = [];
  for (let i = 0; i < PLACES.length; i++) {
    const id = PLACES[i].id;
    const max = regionMaxStock(id);
    if (max > 0) {
      stocks.push({ place: id, remaining: max, max: max });
    }
  }
  return stocks;
}

export function isNight(hour: number): boolean {
  return hour < 6 || hour >= 20;
}

export function morningRestHours(hour: number): number {
  return hour < 6 ? (6 - hour) : (30 - hour);
}

export function regionStock(game: GameState, placeId: string): RegionStock {
  const max = regionMaxStock(placeId);
  if (max === 0) { return { place: placeId, remaining: 0, max: 0 }; }
  const list = game.regionStocks;
  if (list) {
    const found = list.find((entry: RegionStock) => entry.place === placeId);
    if (found) { return found; }
  }
  return { place: placeId, remaining: max, max: max };
}

export function waterStockRemaining(game: GameState): number {
  return typeof game.waterStock === 'number' ? game.waterStock : MAX_WATER_STOCK;
}

export function newGame(day: number = 1): GameState {
  return {
    format: 4, day: day, hour: 8, health: 100, hunger: 80, spirit: 80, stamina: 100,
    campfire: false, inventory: [], warehouse: [{ id: 'berries', count: 4 }, { id: 'medicine', count: 2 },
      { id: 'bandage', count: 2 }, { id: 'water', count: 2 }],
    ground: PLACES.map((place) => ({ place: place.id, items: [] } as RegionCache)),
    loadout: [{ id: 'berries', count: 2 }, { id: 'medicine', count: 1 }, { id: 'water', count: 1 }],
    journal: ['海潮把我推上岸。物资匮乏，我必须精打细算地活下来。'], location: 'camp',
    discovered: ['camp'], visits: [], kills: [],
    buildings: [{ id: 'bed', level: 1 }, { id: 'workbench', level: 1 }, { id: 'warehouse', level: 1 }],
    weapon: '', armor: '', wear: [], chapter: 0, flags: [], tutorial: 0,
    story: 'awakening', storyLine: 0, pendingEvent: '', seenEvents: [],
    journey: null, job: null, battle: null, ending: '', poison: 0,
    explorationCount: 0, battleCount: 0, craftCount: 0,
    regionStocks: defaultRegionStocks(), waterStock: MAX_WATER_STOCK
  };
}
function integer(value: number, min: number, max: number): boolean {
  return typeof value === 'number' && Number.isSafeInteger(value) && value >= min && value <= max;
}
function strings(values: string[], maximum: number): boolean {
  return Array.isArray(values) && values.length <= maximum &&
    values.every((value: string) => typeof value === 'string' && value.length <= 300);
}
export function count(game: GameState, id: string): number {
  const stack = game.inventory.find((item: StackItem) => item.id === id);
  return stack ? stack.count : 0;
}
export function buildingLevel(game: GameState, id: string): number {
  const building = game.buildings.find((entry: Building) => entry.id === id);
  return building ? building.level : 0;
}
export function capacity(game: GameState): number { return 36; }
export function stackCount(items: StackItem[], id: string): number { return items.find((entry: StackItem) => entry.id === id)?.count || 0; }
export function stackWeight(items: StackItem[]): number { return items.reduce((sum: number, entry: StackItem) => sum + itemDef(entry.id).weight * entry.count, 0); }
export function warehouseCapacity(game: GameState): number { return 80 * buildingLevel(game, 'warehouse'); }
export function groundItems(game: GameState): StackItem[] { return game.ground.find((cache: RegionCache) => cache.place === game.location)?.items || []; }
export function supplyCount(game: GameState, id: string): number { return count(game, id) + (game.location === 'camp' ? stackCount(game.warehouse, id) : 0); }
function owned(game: GameState, id: string): number {
  return count(game, id) + stackCount(game.warehouse, id) + (game.weapon === id ? 1 : 0) + (game.armor === id ? 1 : 0) +
    game.ground.reduce((sum: number, cache: RegionCache) => sum + stackCount(cache.items, id), 0);
}
function validStacks(items: StackItem[]): boolean {
  return Array.isArray(items) && items.length <= ITEMS.length && items.every((entry: StackItem) =>
    entry && ITEMS.some((item) => item.id === entry.id) && integer(entry.count, 1, 1000000)) &&
    new Set(items.map((entry: StackItem) => entry.id)).size === items.length;
}

export function weight(game: GameState): number {
  return stackWeight(game.inventory) + (game.weapon ? itemDef(game.weapon).weight : 0) + (game.armor ? itemDef(game.armor).weight : 0);
}
export function durability(game: GameState, id: string): number {
  const wear = game.wear.find((entry: GearWear) => entry.id === id);
  return wear ? wear.remaining : 0;
}
export function readGame(text: string): GameState {
  const game = JSON.parse(text) as GameState;
  if (!game || game.format !== 4) { throw new Error('开发版存档已更新，请开始新旅程'); }
  const places = PLACES.map((place) => place.id);
  const enemies = ENEMIES.map((enemy) => enemy.id);
  if (!integer(game.day, 1, 1000000) || !integer(game.hour, 0, 23) ||
    ![game.health, game.hunger, game.spirit, game.stamina].every((v: number) => integer(v, 0, 100)) ||
    !integer(game.chapter, 0, 5) || !integer(game.tutorial, 0, GUIDE.length) ||
    !integer(game.poison, 0, 10) || !integer(game.explorationCount, 0, 10000000) ||
    !integer(game.battleCount, 0, 10000000) || !integer(game.craftCount, 0, 10000000) ||
    typeof game.campfire !== 'boolean' || !places.includes(game.location) ||
    !strings(game.journal, 30) || !strings(game.flags, 100) || !strings(game.discovered, 9) ||
    !game.discovered.every((id: string) => places.includes(id)) || !strings(game.visits, 9) ||
    !game.visits.every((id: string) => places.includes(id)) || !strings(game.kills, 8) ||
    !game.kills.every((id: string) => enemies.includes(id)) || !strings(game.seenEvents, 15) ||
    !game.seenEvents.every((id: string) => EVENTS.some((event) => event.id === id)) ||
    !Array.isArray(game.inventory) || game.inventory.length > ITEMS.length ||
    !game.inventory.every((entry: StackItem) => entry && ITEMS.some((item) => item.id === entry.id) && integer(entry.count, 1, 1000000)) ||
    new Set(game.inventory.map((entry: StackItem) => entry.id)).size !== game.inventory.length ||
    !Array.isArray(game.buildings) || game.buildings.length > 7 ||
    !game.buildings.every((entry: Building) => entry && ['bed','workbench','fire','collector','medic','fence','warehouse'].includes(entry.id) && integer(entry.level, 1, entry.id === 'warehouse' ? 3 : 2)) ||
    new Set(game.buildings.map((entry: Building) => entry.id)).size !== game.buildings.length ||
    !Array.isArray(game.wear) || game.wear.length > 8 ||
    !game.wear.every((entry: GearWear) => entry && ITEMS.some((item) => item.id === entry.id && item.durability > 0) && integer(entry.remaining, 0, itemDef(entry.id).durability)) ||
    new Set(game.wear.map((entry: GearWear) => entry.id)).size !== game.wear.length ||
    typeof game.weapon !== 'string' || typeof game.armor !== 'string' ||
    (game.weapon !== '' && (itemDef(game.weapon).kind !== '武器' || durability(game, game.weapon) < 1)) ||
    (game.armor !== '' && (itemDef(game.armor).kind !== '防具' || durability(game, game.armor) < 1)) ||
    !['', 'dead', 'escaped'].includes(game.ending) || typeof game.story !== 'string' ||
    (game.story !== '' && !STORIES.some((story) => story.id === game.story)) ||
    !integer(game.storyLine, 0, 20) ||
    (game.story !== '' && game.storyLine >= (STORIES.find((story) => story.id === game.story) || STORIES[0]).lines.length) ||
    typeof game.pendingEvent !== 'string' || (game.pendingEvent !== '' && !EVENTS.some((event) => event.id === game.pendingEvent))) {
    throw new Error('存档校验失败，已保留当前进度');
  }
  if (!validStacks(game.warehouse) || !validStacks(game.loadout) || !Array.isArray(game.ground) || game.ground.length !== PLACES.length ||
    new Set(game.ground.map((cache: RegionCache) => cache.place)).size !== PLACES.length ||
    !game.ground.every((cache: RegionCache) => places.includes(cache.place) && validStacks(cache.items))) { throw new Error('仓储存档损坏'); }
  if (game.campfire !== (buildingLevel(game, 'fire') > 0)) { throw new Error('营地存档不一致'); }
  if (game.journey !== null && (!game.journey || !places.includes(game.journey.from) || !places.includes(game.journey.to) ||
    game.location !== game.journey.from || game.journey.to === game.journey.from ||
    game.journey.total !== 8 || !integer(game.journey.step, 0, 7))) { throw new Error('移动存档损坏'); }
  const savedJob = game.job;
  if (savedJob !== null && (!savedJob || !RECIPES.some((recipe: RecipeDef) => recipe.id === savedJob.recipeId) ||
    savedJob.total !== 8 || !integer(savedJob.step, 0, 7))) { throw new Error('制作存档损坏'); }
  if (game.battle !== null) {
    const battle = game.battle;
    if (!battle || !enemies.includes(battle.enemyId) || typeof battle.training !== 'boolean' ||
      battle.maxHealth !== (battle.training ? 38 : enemyDef(battle.enemyId).health) ||
      !integer(battle.health, 0, battle.maxHealth) || !integer(battle.round, 1, 100000) ||
      !['active', 'victory', 'defeat'].includes(battle.phase) || !strings(battle.log, 12) ||
      !integer(battle.dealt, 0, 1000) || !integer(battle.received, 0, 1000) ||
      (battle.phase === 'victory' && battle.health !== 0)) { throw new Error('战斗存档损坏'); }
  }
  if ((game.journey !== null ? 1 : 0) + (game.job !== null ? 1 : 0) + (game.battle !== null ? 1 : 0) > 1) {
    throw new Error('行动存档不一致');
  }
  const normalizedStocks: RegionStock[] = [];
  for (let i = 0; i < PLACES.length; i++) {
    const pid = PLACES[i].id;
    const max = regionMaxStock(pid);
    if (max > 0) {
      const existing = Array.isArray(game.regionStocks)
        ? game.regionStocks.find((s: RegionStock) => s && s.place === pid) : undefined;
      const rem = existing && integer(existing.remaining, 0, max) ? existing.remaining : max;
      normalizedStocks.push({ place: pid, remaining: rem, max: max });
    }
  }
  game.regionStocks = normalizedStocks;
  game.waterStock = typeof game.waterStock === 'number' && integer(game.waterStock, 0, MAX_WATER_STOCK)
    ? game.waterStock : MAX_WATER_STOCK;
  return game;
}
function flag(game: GameState, id: string): void { if (!game.flags.includes(id)) { game.flags.push(id); } }
function clamp(value: number): number { return Math.max(0, Math.min(100, value)); }
function add(game: GameState, id: string, amount: number): number {
  const definition = itemDef(id);
  const room = definition.weight > 0 ? Math.max(0, Math.floor((capacity(game) - weight(game)) / definition.weight)) : amount;
  const received = Math.max(0, Math.min(amount, room, 1000000 - count(game, id)));
  if (received > 0) {
    const entry = game.inventory.find((item: StackItem) => item.id === id);
    if (entry) { entry.count += received; } else { game.inventory.push({ id: id, count: received }); }
  }
  return received;
}
function take(game: GameState, id: string, amount: number): void {
  const entry = game.inventory.find((item: StackItem) => item.id === id);
  if (entry) { entry.count -= amount; }
  game.inventory = game.inventory.filter((item: StackItem) => item.count > 0);
}
function merge(items: StackItem[], id: string, amount: number): void {
  const entry = items.find((stack: StackItem) => stack.id === id);
  if (entry) { entry.count += amount; } else if (amount > 0) { items.push({ id: id, count: amount }); }
}
function subtract(items: StackItem[], id: string, amount: number): void {
  const entry = items.find((stack: StackItem) => stack.id === id);
  if (entry) { entry.count -= amount; }
  const index = items.findIndex((stack: StackItem) => stack.count === 0);
  if (index >= 0) { items.splice(index, 1); }
}
function storeCamp(game: GameState, id: string, amount: number): number {
  const unit = itemDef(id).weight;
  const room = unit > 0 ? Math.max(0, Math.floor((warehouseCapacity(game) - stackWeight(game.warehouse)) / unit)) : amount;
  const stored = Math.min(amount, room);
  merge(game.warehouse, id, stored);
  return stored;
}
function depositAll(game: GameState): string {
  let stored = 0;
  game.inventory.slice().forEach((entry: StackItem) => {
    const amount = storeCamp(game, entry.id, entry.count);
    subtract(game.inventory, entry.id, amount); stored += amount;
  });
  return '自动入库 ' + stored + ' 份物品' + (game.inventory.length > 0 ? '，仓库已满，余下物品保留在行囊。' : '。');
}
function takeSupply(game: GameState, id: string, amount: number): void {
  const stored = game.location === 'camp' ? Math.min(amount, stackCount(game.warehouse, id)) : 0;
  subtract(game.warehouse, id, stored); take(game, id, amount - stored);
}
function loot(game: GameState, stacks: StackItem[]): string {
  return stacks.map((entry: StackItem) => {
    const received = game.location === 'camp' ? storeCamp(game, entry.id, entry.count) : add(game, entry.id, entry.count);
    const remaining = entry.count - received;
    if (remaining > 0) { merge(groundItems(game), entry.id, remaining); }
    return itemDef(entry.id).name + ' +' + received + (remaining > 0 ? '（当地暂存 ' + remaining + '）' : '');
  }).join('，');
}
function regenerateDailyResources(game: GameState): void {
  if (!game.regionStocks) { game.regionStocks = defaultRegionStocks(); }
  for (let i = 0; i < game.regionStocks.length; i++) {
    const entry = game.regionStocks[i];
    if (entry.remaining < entry.max) {
      entry.remaining = Math.min(entry.max, entry.remaining + 1);
    }
  }
  game.waterStock = MAX_WATER_STOCK;
}

function advance(game: GameState, hours: number): number {
  let poisonDamage = 0;
  for (let elapsed = 0; elapsed < hours && game.health > 0; elapsed++) {
    game.hour++;
    if (game.hour === 24) {
      game.hour = 0;
      game.day++;
      regenerateDailyResources(game);
    }
    game.hunger = clamp(game.hunger - 3);
    if (game.hunger === 0) { game.health = clamp(game.health - 6); }
    if (game.poison > 0 && game.health > 0) {
      const damage = Math.min(game.health, 3);
      game.health -= damage; poisonDamage += damage; game.poison--;
    }
    if (isNight(game.hour)) {
      const spiritLoss = game.location === 'camp' ? (game.campfire ? 1 : 2) : 3;
      game.spirit = clamp(game.spirit - spiritLoss);
    }
    if (game.spirit <= 15) {
      game.stamina = clamp(game.stamina - 2);
    }
  }
  return poisonDamage;
}
function wearGear(game: GameState, id: string): void {
  if (!id) { return; }
  const wear = game.wear.find((entry: GearWear) => entry.id === id);
  if (wear) {
    wear.remaining = Math.max(0, wear.remaining - 1);
    if (wear.remaining === 0) {
      take(game, id, 1);
      if (game.weapon === id) { game.weapon = ''; }
      if (game.armor === id) { game.armor = ''; }
      game.wear = game.wear.filter((entry: GearWear) => entry.id !== id);
    }
  }
}
function openStory(game: GameState, id: string): void { game.story = id; game.storyLine = 0; }
function progress(game: GameState): void {
  if (game.story || game.pendingEvent || game.battle || game.ending || game.journey || game.job) { return; }
  if (game.chapter === 0 && game.campfire) { game.chapter = 1; openStory(game, 'fire'); }
  else if (game.chapter === 1 && game.flags.includes('firstKill')) { game.chapter = 2; openStory(game, 'hunt'); }
  else if (game.chapter === 2 && game.flags.includes('caveClue')) { game.chapter = 3; openStory(game, 'cave'); }
  else if (game.chapter === 3 && game.flags.includes('ruinsClue')) { game.chapter = 4; openStory(game, 'ruins'); }
  else if (game.chapter === 4 && game.flags.includes('wreckClear')) { game.chapter = 5; openStory(game, 'wreck'); }
}
function completeGuide(game: GameState, action: string): void {
  switch (game.tutorial) {
    case 0: if (action === 'guideNext') { game.tutorial++; } break;
    case 1: if (action === 'visit:1') { game.tutorial++; } break;
    case 2: if (action === 'arrive:forest') { game.tutorial++; } break;
    case 3: if (action === 'explore' && game.location === 'forest') { game.tutorial++; } break;
    case 4: if (action === 'visit:2') { game.tutorial++; } break;
    case 5: if (action === 'use:berries') { game.tutorial++; } break;
    case 6: if (action === 'arrive:camp') { game.tutorial++; } break;
    case 7: if (game.campfire) { game.tutorial++; } break;
    case 8: if (action === 'arrive:coast') { game.tutorial++; } break;
    case 9: if (action === 'explore' && game.location === 'coast') { game.tutorial++; } break;
    case 10: if (action === 'crafted:cookFish' || (action === 'guideNext' && supplyCount(game, 'cookedFish') > 0)) { game.tutorial++; } break;
    case 11: if (supplyCount(game, 'spear') > 0) { game.tutorial++; } break;
    case 12: if (game.weapon === 'spear') { game.tutorial++; } break;
    case 13: if (game.battle && game.battle.training) { game.tutorial++; } break;
    case 14: if (action === 'attack') { game.tutorial++; } break;
    case 15: if (action === 'use:medicine' || action === 'use:bandage' || action === 'use:herb') { game.tutorial++; } break;
    case 16: if (action === 'flee') { game.tutorial++; } break;
    case 17: if (action === 'uploaded') { game.tutorial++; } break;
  }
  if (game.battle && game.battle.phase === 'victory' && game.tutorial >= 14 && game.tutorial <= 16) {
    game.tutorial = 17;
  }
}
export function quest(game: GameState): string {
  if (game.ending === 'escaped') { return '你已成功逃离荒岛。'; }
  if (game.ending === 'dead') { return '本次生存结束，可重新开始。'; }
  switch (game.chapter) {
    case 0: return '建立营地：收集木材 ×6、石块 ×2，搭建营火。';
    case 1: return '猎人的足迹：制作武器，在森林赢得一场真实战斗。';
    case 2: return '静默电波：准备火把，探索北面的溶洞。';
    case 3: return '旧日航线：前往古代遗迹，寻找罗盘与航海日志。';
    case 4: return '最后的威胁：准备装备，在沉船击败野猪王。';
    default: return game.flags.includes('boatRepaired') ?
      '驶向大海：带上淡水 ×3、肉干 ×2，在沉船起航。' :
      '修复船体：在沉船提交木板 ×6、绳索 ×3、船帆 ×1、修理工具 ×1。';
  }
}
export function canCraft(game: GameState, recipe: RecipeDef): string {
  if (game.location !== 'camp') { return '需要回到营地制作'; }
  if (game.job) { return '正在制作，请稍候'; }
  if (!recipe.building && buildingLevel(game, recipe.station) < recipe.stationLevel) { return '需要对应设施达到等级 ' + recipe.stationLevel; }
  if (recipe.building && buildingLevel(game, recipe.building) >= recipe.level) { return '此建筑已完成'; }
  if (recipe.level > 1 && buildingLevel(game, recipe.building) !== recipe.level - 1) { return '需要先建造基础建筑'; }
  if (['cookFish','cookMeat','driedMeat','iron','charcoal'].includes(recipe.id) && !game.campfire) { return '需要营火'; }
  if (recipe.id === 'medicine' && buildingLevel(game, 'medic') === 0) { return '需要医药台'; }
  if (['leatherArmor','repairKit'].includes(recipe.id) && buildingLevel(game, 'workbench') < 2) { return '需要二级工作台'; }
  if (['sail','repairKit'].includes(recipe.id) && game.chapter < 4) { return '需要先找到遗迹中的航海日志'; }
  if (recipe.output && ['武器','防具','工具'].includes(itemDef(recipe.output).kind) && owned(game, recipe.output) > 0) {
    return '已拥有此装备或工具';
  }
  const missing = recipe.costs.filter((cost: StackItem) => supplyCount(game, cost.id) < cost.count);
  if (missing.length > 0) { return '材料不足：' + missing.map((cost: StackItem) => itemDef(cost.id).name).join('、'); }
  return '';
}
function enemyTurn(game: GameState, random: number, defending: boolean = false): string {
  const battle = game.battle;
  if (!battle || battle.phase !== 'active') { return ''; }
  const enemy = enemyDef(battle.enemyId);
  const defense = game.armor ? itemDef(game.armor).defense : 0;
  let damage = Math.max(1, (battle.training ? 3 : enemy.attack) + (random < 0.2 ? 2 : 0) - defense);
  if (defending) { damage = Math.max(1, Math.floor(damage / 2)); }
  if (battle.training) { damage = Math.min(damage, Math.max(0, game.health - 1)); }
  game.health = clamp(game.health - damage); battle.received = damage; battle.round++;
  wearGear(game, game.armor);
  const poisoned = !battle.training && battle.enemyId === 'snake' && random < 0.4;
  if (poisoned) { game.poison = 3; }
  const line = `${enemy.name}反击，生命 -${damage}${poisoned ? '（中毒）' : ''}`;
  battle.log.unshift(line); battle.log = battle.log.slice(0, 10);
  return line;
}
export function act(current: GameState, action: string, random: number = Math.random()): GameActionResult {
  const game = readGame(JSON.stringify(current));
  random = Math.max(0, Math.min(0.999999, random));
  let message = '';
  let poisonDamage = 0;
  let guideAction = action;
  const reject = (reason: string): GameActionResult => ({ game: current, changed: false, message: reason });
  if (action === 'guideSkip') { game.tutorial = GUIDE.length; message = '已跳过引导，可在生存手册重新开启。'; }
  else if (action === 'guideReplay') { game.tutorial = 0; message = '已重新开启引导。'; }
  else if (action.startsWith('visit:') || action === 'guideNext' || action === 'uploaded') {
    completeGuide(game, action);
    return { game: game, changed: game.tutorial !== current.tutorial, message: '' };
  } else {
    if (game.ending) { return reject('本次旅程已结束'); }
    const parts = action.split(':');
    const command = parts[0]; const id = parts.length > 1 ? parts[1] : '';
    if (game.story) {
      const story = STORIES.find((entry) => entry.id === game.story) || STORIES[0];
      if (action === 'storyNext' && game.storyLine < story.lines.length - 1) {
        game.storyLine++;
        return { game: game, changed: true, message: '' };
      }
      if (command !== 'storyChoice' || !integer(Number(id), 0, story.choices.length - 1) || game.storyLine !== story.lines.length - 1) {
        return reject('请先完成当前剧情');
      }
      if (game.story === 'awakening') { loot(game, Number(id) === 0 ? [{ id: 'medicine', count: 1 }] : [{ id: 'berries', count: 4 }]); }
      if (game.story === 'fire') { loot(game, Number(id) === 0 ? [{ id: 'cloth', count: 2 }, { id: 'vines', count: 2 }] : [{ id: 'berries', count: 4 }]); }
      if (game.story === 'cave') {
        if (Number(id) === 0 && count(game, 'medicine') < 1) { return reject('需要一份汤药才能留下物资，可以选择带走补给'); }
        if (Number(id) === 0) { take(game, 'medicine', 1); game.spirit = clamp(game.spirit + 20); }
        else { loot(game, [{ id: 'bandage', count: 2 }, { id: 'water', count: 2 }]); }
      }
      if (game.story === 'escape') { game.ending = 'escaped'; }
      message = story.title + ' · ' + story.choices[Number(id)]; game.story = ''; game.storyLine = 0;
    } else if (game.pendingEvent) {
      const event = EVENTS.find((entry) => entry.id === game.pendingEvent) || EVENTS[0];
      if (command !== 'eventChoice' || !['0','1'].includes(id)) { return reject('请先处理眼前的事件'); }
      if (id === '0') {
        game.health = clamp(game.health + event.health); game.spirit = clamp(game.spirit + event.spirit);
        game.stamina = clamp(game.stamina + event.stamina);
        message = event.title + '：' + loot(game, event.loot);
        if (!event.loot.length) { message += '你整理了思绪。'; }
      } else { message = '你绕开了' + event.title + '，继续保持警惕。'; }
      if (!game.seenEvents.includes(event.id)) { game.seenEvents.push(event.id); }
      game.pendingEvent = '';
    } else if (game.journey) {
      if (action !== 'tick') { return reject('正在移动，抵达后再行动'); }
      game.journey.step++;
      if (game.journey.step === game.journey.total) {
        game.location = game.journey.to;
        if (!game.discovered.includes(game.location)) { game.discovered.push(game.location); }
        game.journey = null; guideAction = 'arrive:' + game.location;
        message = '已抵达' + placeDef(game.location).name;
        if (game.location === 'camp') { message += '。' + depositAll(game); }
      }
    } else if (game.job) {
      if (action !== 'tick') { return reject('正在制作，请稍候'); }
      game.job.step++;
      if (game.job.step === game.job.total) {
        const recipe = recipeDef(game.job.recipeId);
        if (recipe.building) {
          const building = game.buildings.find((entry: Building) => entry.id === recipe.building);
          if (building) { building.level = recipe.level; } else { game.buildings.push({ id: recipe.building, level: recipe.level }); }
          game.campfire = buildingLevel(game, 'fire') > 0;
        } else {
          message = loot(game, [{ id: recipe.output, count: recipe.amount }]);
          const item = itemDef(recipe.output);
          if (item.durability > 0) { game.wear.push({ id: item.id, remaining: item.durability }); }
        }
        game.job = null; game.craftCount++; guideAction = 'crafted:' + recipe.id;
        message = recipe.name + '完成' + (message ? '：' + message : '');
      }
    } else if (['withdraw','deposit','pickup'].includes(command) || action === 'pickupAll' || action === 'depositAll' || action === 'packLast') {
      if (game.battle && game.battle.phase === 'active') { return reject('战斗中请先击退敌人或撤退'); }
      if ((command === 'withdraw' || command === 'deposit' || action === 'depositAll' || action === 'packLast') && game.location !== 'camp') { return reject('需要回营地使用仓库'); }
      if (action === 'depositAll') { message = depositAll(game); }
      else if (action === 'packLast') {
        depositAll(game);
        game.loadout.forEach((entry: StackItem) => {
          const amount = Math.min(entry.count, stackCount(game.warehouse, entry.id));
          const received = add(game, entry.id, amount); subtract(game.warehouse, entry.id, received);
        });
        message = '已按上次配置取出可携带的物品，缺少的物品请补充。';
      } else {
        const source = command === 'withdraw' ? game.warehouse : command === 'deposit' ? game.inventory : groundItems(game);
        const requested = Number(parts[2] || '1');
        if (action !== 'pickupAll' && (!ITEMS.some((item) => item.id === id) || !integer(requested, 1, 1000000))) { return reject('无效的物品数量'); }
        const selected = action === 'pickupAll' ? source.slice() : source.filter((entry: StackItem) => entry.id === id);
        if (selected.length === 0) { return reject('此处没有该物品'); }
        let moved = 0;
        selected.forEach((entry: StackItem) => {
          const amount = action === 'pickupAll' ? entry.count : Math.min(requested, entry.count);
          const received = command === 'deposit' ? storeCamp(game, entry.id, amount) : add(game, entry.id, amount);
          subtract(source, entry.id, received); moved += received;
        });
        message = '已转移 ' + moved + ' 份物品，剩余物品仍保留在原处。';
      }
    } else if (command === 'drop') {
      if (!ITEMS.some((item) => item.id === id) || count(game, id) < 1) { return reject('没有此物品'); }
      if (game.weapon === id || game.armor === id || itemDef(id).kind === '关键') { return reject('请先卸下装备，关键物品不可丢弃'); }
      take(game, id, 1);
      merge(groundItems(game), id, 1);
      message = '放在当地：' + itemDef(id).name + ' ×1';
    } else if (command === 'use') {
      if (!ITEMS.some((item) => item.id === id) || supplyCount(game, id) < 1) { return reject('此物品数量不足'); }
      const item = itemDef(id);

      if (item.heal === 0 && item.food === 0 && item.spirit === 0) { return reject('此物品无法直接使用'); }
      if (item.food > 0 && game.hunger === 100 && (item.spirit === 0 || game.spirit === 100)) { return reject('当前无需补充食物'); }
      if (item.heal > 0 && game.health === 100 && (game.poison === 0 || !['herb','medicine'].includes(id))) { return reject('生命已满'); }
      if (item.heal === 0 && item.food === 0 && game.spirit === 100) { return reject('当前无需恢复精神'); }
      const beforeHealth = game.health;
      const cured = game.poison > 0 && ['herb','medicine'].includes(id);
      takeSupply(game, id, 1); game.health = clamp(game.health + item.heal);
      game.hunger = clamp(game.hunger + item.food); game.spirit = clamp(game.spirit + item.spirit);
      if (['herb','medicine'].includes(id)) { game.poison = 0; }
      message = '使用了' + item.name;
      if (game.health > beforeHealth) { message += '，生命 +' + (game.health - beforeHealth); }
      if (cured) { message += '，已解毒'; }
      if (game.battle && game.battle.phase === 'active') { game.battle.dealt = 0; message += '。' + enemyTurn(game, random); }
    } else if (game.battle) {
      const battle = game.battle; const enemy = enemyDef(battle.enemyId);
      if ((action === 'claim' || action === 'leaveLoot') && battle.phase === 'victory') {
        if (battle.training) { message = '教学战斗结束。'; }
        else {
          if (action === 'leaveLoot') {
            enemy.loot.forEach((entry: StackItem) => { merge(groundItems(game), entry.id, entry.count); });
            message = '战利品已留在当地，可随时回来领取。';
          } else { message = '获得战利品：' + loot(game, enemy.loot); }
        }
        game.battle = null;
      } else if (battle.phase !== 'active') { return reject('请先领取战利品'); }
      else if (action === 'flee') {
        if (battle.training || random > 0.25) { game.battle = null; game.stamina = clamp(game.stamina - 5); message = '你成功脱离了战斗，体力 -5。'; }
        else { battle.dealt = 0; message = '撤退失败。' + enemyTurn(game, random); }
      } else if (action === 'defend') {
        battle.dealt = 0; message = '你采取防御姿态。' + enemyTurn(game, random, true);
      } else if (action === 'attack') {
        if (game.weapon === 'bow' && count(game, 'arrows') < 1) { return reject('箭矢不足，请逃跑或补充箭矢'); }
        if (game.weapon === 'bow') { take(game, 'arrows', 1); }
        let damage = Math.max(1, 5 + (game.weapon ? itemDef(game.weapon).attack : 0) - enemy.defense);
        if (random < 0.08 && !battle.training) { damage = 0; }
        if (random > 0.9) { damage = Math.floor(damage * 1.5); }
        battle.dealt = damage; battle.received = 0; battle.health = Math.max(0, battle.health - damage);
        wearGear(game, game.weapon);
        message = damage === 0 ? '攻击落空。' : `你造成了 ${damage} 点伤害。`;
        battle.log.unshift(message);
        if (battle.health === 0) {
          battle.phase = 'victory'; game.battleCount++;
          if (!battle.training) {
            flag(game, 'firstKill');
            if (!game.kills.includes(enemy.id)) { game.kills.push(enemy.id); }
            if (enemy.id === 'guardian') { flag(game, 'wreckClear'); }
          }
          message += '战斗胜利！';
        } else { message += enemyTurn(game, random); }
      } else { return reject('战斗中只能攻击、防御、使用物品或撤退'); }
    } else if (command === 'travel') {
      if (!PLACES.some((place) => place.id === id) || id === game.location) { return reject('请选择其他地点'); }
      const place = placeDef(id);
      if (place.chapter > game.chapter) { return reject('需要先推进主线剧情，才能找到这里的道路'); }
      if (game.stamina < place.stamina) { return reject('体力不足，请先歇息或回营地休息'); }
      if (game.location === 'camp') { game.loadout = game.inventory.map((entry: StackItem) => ({ id: entry.id, count: entry.count } as StackItem)); }
      game.stamina -= place.stamina; poisonDamage += advance(game, place.hours);
      game.journey = { from: game.location, to: id, step: 0, total: 8 };
      message = '出发前往' + place.name + `，耗时 ${place.hours} 小时。`;
    } else if (action === 'explore') {
      if (game.location === 'camp') { return reject('请先在地图上前往一个探索地点'); }
      if (game.stamina < 14) { return reject('探索需要 14 点体力'); }
      if (game.location === 'cave' && count(game, 'torch') < 1) { return reject('溶洞太暗，需要先制作火把'); }
      const place = placeDef(game.location);
      const tutorialGather = game.tutorial === 3 && game.location === 'forest';
      const training = game.tutorial === 13 && game.location === 'forest';
      const firstHunt = game.chapter === 1 && game.location === 'forest' && game.tutorial >= 17 && !game.flags.includes('firstKill');
      const guardian = game.location === 'wreck' && !game.flags.includes('wreckClear');
      const needsStoryClue = (game.location === 'cave' && !game.flags.includes('caveClue')) ||
        (game.location === 'ruins' && !game.flags.includes('ruinsClue'));
      const stock = regionStock(game, game.location);
      if (stock.remaining <= 0 && !tutorialGather && !training && !firstHunt && !guardian && !needsStoryClue) {
        return reject('该区域资源已枯竭，请等待次日自然恢复或前往其他区域');
      }
      if (game.location === 'cave') { take(game, 'torch', 1); }
      const nightExplore = isNight(game.hour);
      game.stamina -= 14;
      if (nightExplore) { game.spirit = clamp(game.spirit - 3); }
      poisonDamage += advance(game, 1); game.explorationCount++;
      if (!game.visits.includes(game.location)) { game.visits.push(game.location); }
      let gains: StackItem[] = [];
      if (tutorialGather) {
        gains = [{ id: 'wood', count: 6 }, { id: 'stone', count: 2 }, { id: 'berries', count: 2 }];
      } else if (stock.remaining > 0) {
        const scarce = stock.remaining === 1;
        for (let i = 0; i < place.loot.length; i++) {
          const entry = place.loot[i];
          if (scarce && i > 0) { continue; }
          if (!scarce && i >= 2 && random > 0.45) { continue; }
          const scaled = Math.max(1, Math.floor(entry.count * 0.6));
          gains.push({ id: entry.id, count: scaled });
        }
        stock.remaining = Math.max(0, stock.remaining - 1);
      }
      if (gains.length > 0) {
        message = place.name + '：' + loot(game, gains);
      } else {
        message = place.name + '：四周资源稀疏，仅搜索了地形线索';
      }
      if (game.weapon === 'axe' && game.location === 'forest' && gains.length > 0) {
        loot(game, [{ id: 'wood', count: 1 }]);
        message += '（石斧额外砍伐木材 +1）';
      }
      if (stock.remaining === 0 && !tutorialGather && !training) {
        message += '（此地资源已采尽，次日将缓慢再生）';
      }
      if (nightExplore) { message += '（夜探耗神，精神 -3）'; }
      if (game.location === 'cave' && !game.flags.includes('caveClue')) {
        loot(game, [{ id: 'radioPart', count: 1 }]); flag(game, 'caveClue'); message += '。发现无线电零件与一张纸条。';
      }
      if (game.location === 'ruins' && !game.flags.includes('ruinsClue')) {
        loot(game, [{ id: 'compass', count: 1 }]); flag(game, 'ruinsClue'); message += '。发现旧罗盘与航海日志。';
      }
      const encounterRate = nightExplore ? 0.5 : 0.34;
      const encounter = training || firstHunt || guardian || (game.tutorial >= GUIDE.length && random < encounterRate);
      if (encounter && game.health > 0) {
        const enemyId = training || firstHunt ? 'boar' : guardian ? 'guardian' : place.enemies[Math.floor(random * 100) % place.enemies.length];
        const enemy = enemyDef(enemyId);
        if (training && !game.flags.includes('trainingSupplies')) {
          game.health = Math.max(35, game.health); game.hunger = Math.max(20, game.hunger);
          if (count(game, 'medicine') === 0) { add(game, 'medicine', 1); }
          flag(game, 'trainingSupplies');
        }
        game.battle = { enemyId: enemyId, health: training ? 38 : enemy.health, maxHealth: training ? 38 : enemy.health,
          round: 1, phase: 'active', training: training, log: ['遭遇' + enemy.name], dealt: 0, received: 0 };
        message += '。遭遇' + enemy.name + '！';
      } else if (game.tutorial >= GUIDE.length && random > 0.68 && game.health > 0) {
        game.pendingEvent = EVENTS[Math.floor(random * 1000) % EVENTS.length].id;
      }
    } else if (command === 'craft') {
      if (!RECIPES.some((recipe) => recipe.id === id)) { return reject('未知配方'); }
      const recipe = recipeDef(id); const reason = canCraft(game, recipe);
      if (reason) { return reject(reason); }
      if (parts[2] !== recipe.station) { return reject('请在对应设施中操作'); }
      recipe.costs.forEach((cost: StackItem) => { takeSupply(game, cost.id, cost.count); });
      poisonDamage += advance(game, recipe.hours); game.job = { recipeId: id, step: 0, total: 8 }; message = '开始' + recipe.name;
    } else if (command === 'equip') {
      if (supplyCount(game, id) < 1 || !['武器','防具'].includes(itemDef(id).kind) || durability(game, id) < 1) { return reject('没有可装备的物品'); }
      takeSupply(game, id, 1);
      const previous = itemDef(id).kind === '武器' ? game.weapon : game.armor;
      if (previous) { loot(game, [{ id: previous, count: 1 }]); }
      if (itemDef(id).kind === '武器') { game.weapon = id; } else { game.armor = id; }
      message = '装备了' + itemDef(id).name;
    } else if (command === 'unequip') {
      const previous = id === 'weapon' ? game.weapon : id === 'armor' ? game.armor : '';
      if (!previous) { return reject('该装备栏为空'); }
      if (id === 'weapon') { game.weapon = ''; } else { game.armor = ''; }
      loot(game, [{ id: previous, count: 1 }]);
      message = '已卸下装备';
    } else if (action === 'catchBreath') {
      poisonDamage += advance(game, 2);
      if (game.health > 0) { game.stamina = clamp(game.stamina + 16); }
      message = '你在隐蔽处歇息了 2 小时，体力 +16。';
    } else if (action === 'rest' || action === 'restMorning') {
      if (game.location !== 'camp') { return reject('需要回到营地休息'); }
      const hours = action === 'rest' ? 4 : morningRestHours(game.hour);
      poisonDamage += advance(game, hours);
      if (game.health > 0) {
        game.stamina = clamp(game.stamina + Math.floor((buildingLevel(game, 'bed') >= 2 ? 60 : 40) * hours / 4));
        game.spirit = clamp(game.spirit + 14 + (buildingLevel(game, 'fence') > 0 ? 6 : 0));
        if (game.hunger > 25) { game.health = clamp(game.health + (buildingLevel(game, 'bed') >= 2 ? 12 : 6)); }
      }
      message = '休息了 ' + hours + ' 小时，恢复了体力和精神。';
    } else if (action === 'collectWater') {
      if (game.location !== 'camp' || buildingLevel(game, 'collector') === 0) { return reject('需要营地集水设施'); }
      if (waterStockRemaining(game) <= 0) { return reject('今日集水已达上限，请等待次日晨露与降水补充'); }
      if (game.stamina < 4) { return reject('收集淡水需要 4 点体力'); }
      const collected = supplyCount(game, 'waterBottle') > 0 ? 2 : 1;
      game.stamina -= 4;
      game.waterStock = Math.max(0, waterStockRemaining(game) - 1);
      poisonDamage += advance(game, 1);
      message = '收集饮水：' + loot(game, [{ id: 'water', count: collected }]) +
        `（今日剩余可集水 ${game.waterStock}/${MAX_WATER_STOCK} 次）`;
    } else if (action === 'repairBoat') {
      if (game.location !== 'wreck' || game.chapter < 5 || game.flags.includes('boatRepaired')) { return reject('需要先击退沉船的守卫'); }
      const costs: StackItem[] = [{ id: 'plank', count: 6 }, { id: 'rope', count: 3 }, { id: 'sail', count: 1 }, { id: 'repairKit', count: 1 }];
      if (costs.some((cost: StackItem) => count(game, cost.id) < cost.count)) { return reject('需要木板 ×6、绳索 ×3、船帆 ×1、修理工具 ×1'); }
      costs.forEach((cost: StackItem) => { take(game, cost.id, cost.count); }); poisonDamage += advance(game, 2); flag(game, 'boatRepaired'); message = '船体修复完成。准备好补给就可以起航。';
    } else if (action === 'escape') {
      if (game.location !== 'wreck' || !game.flags.includes('boatRepaired')) { return reject('需要先修复逃生船'); }
      if (count(game, 'water') < 3 || count(game, 'driedMeat') < 2) { return reject('起航需要淡水 ×3、肉干 ×2'); }
      take(game, 'water', 3); take(game, 'driedMeat', 2); openStory(game, 'escape'); message = '你升起船帆，驶向大海。';
    } else { return reject('当前无法执行此行动'); }
  }
  if (poisonDamage > 0) { message += '。中毒伤害：生命 −' + poisonDamage + (game.poison === 0 ? '，毒性已消退' : ''); }
  completeGuide(game, guideAction);
  if (game.health === 0) {
    game.ending = 'dead'; game.journey = null; game.job = null;
    if (game.battle) { game.battle.phase = 'defeat'; }
    message += '。本次生存结束。';
  }
  progress(game);
  if (message) { game.journal.unshift(`第 ${game.day} 天 ${game.hour}:00 · ${message}`); game.journal = game.journal.slice(0, 25); }
  return { game: game, changed: true, message: message };
}
