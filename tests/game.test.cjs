const fs = require('fs');
const vm = require('vm');
const assert = require('node:assert/strict');
const ts = require('D:/deveco studio/sdk/default/openharmony/ets/build-tools/ets-loader/node_modules/typescript');
const cache = {};
function load(name) {
  if (cache[name]) return cache[name];
  const source = fs.readFileSync('entry/src/main/ets/model/' + name + '.ets', 'utf8');
  const output = ts.transpileModule(source, { compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2021 } }).outputText;
  const module = { exports: {} };
  vm.runInNewContext(output, { module, exports: module.exports, require: id => load(id.replace('./', '')), console, Math, JSON, Number, Array, String, Error });
  return cache[name] = module.exports;
}
const { newGame, readGame, act, count } = load('Game');
const M=load('Game'),C=load('Content');
let game;
function base(){ game=newGame();game.story='';game.tutorial=C.GUIDE.length;game.chapter=2;return game; }
function action(name,random=.5){const result=act(game,name,random);assert.ok(result.changed,name+': '+result.message);game=result.game;assert.deepEqual(JSON.parse(JSON.stringify(readGame(JSON.stringify(game)))),JSON.parse(JSON.stringify(game)));return result;}
function travel(id){action('travel:'+id);for(let i=0;i<8;i++)action('tick');}
function craft(id){const recipe=C.recipeDef(id);action('craft:'+id+':'+recipe.station);for(let i=0;i<8;i++)action('tick');}
function total(id){return count(game,id)+M.stackCount(game.warehouse,id)+game.ground.reduce((sum,c)=>sum+M.stackCount(c.items,id),0)+(game.weapon===id?1:0)+(game.armor===id?1:0);}
function fight(id='boar',victory=false){const e=C.enemyDef(id);game.location='forest';game.battle={enemyId:id,health:victory?0:e.health,maxHealth:e.health,round:1,phase:victory?'victory':'active',training:false,log:['test'],dealt:0,received:0};}
function gear(id,remaining=C.itemDef(id).durability){game.warehouse.push({id,count:1});game.wear.push({id,remaining});action('equip:'+id);}
base();assert.equal(game.format,4);assert.equal(game.inventory.length,0);assert.equal(M.stackCount(game.warehouse,'berries'),5);assert.throws(()=>readGame('{"format":3}'));
action('packLast');assert.equal(count(game,'berries'),3);assert.equal(total('berries'),5);
const beforeStamina=game.stamina;action('travel:forest');assert.equal(act(game,'travel:coast').changed,false);for(let i=0;i<8;i++)action('tick');assert.equal(game.location,'forest');assert.equal(game.stamina,beforeStamina-5);assert.equal(act(game,'tick').changed,false);
action('explore');const wood=total('wood');travel('camp');assert.equal(count(game,'wood'),0);assert.equal(M.stackCount(game.warehouse,'wood'),wood);assert.equal(total('berries'),7);
base();gear('spear');assert.equal(count(game,'spear'),0);assert.equal(game.weapon,'spear');assert.equal(total('spear'),1);assert.equal(M.weight(game),1);travel('forest');travel('camp');assert.equal(game.weapon,'spear');assert.equal(total('spear'),1);action('unequip:weapon');assert.equal(M.stackCount(game.warehouse,'spear'),1);action('equip:spear');assert.equal(M.durability(game,'spear'),40);
// Warehouse overflow retains every item in the bag.
base();game.warehouse=[{id:'wood',count:149}];game.inventory=[{id:'stone',count:5}];game.location='forest';travel('camp');assert.equal(count(game,'stone'),4);assert.equal(M.stackCount(game.warehouse,'stone'),1);assert.equal(total('stone'),5);
// Regional surplus, partial pickup, dropping and revisiting conserve all items.
base();game.location='forest';game.inventory=[{id:'wood',count:50}];action('explore');assert.equal(count(game,'wood'),50);assert.equal(M.stackCount(M.groundItems(game),'wood'),3);assert.equal(M.stackCount(M.groundItems(game),'stone'),1);action('drop:wood');assert.equal(total('wood'),53);action('pickup:stone:1');assert.equal(count(game,'stone'),1);assert.equal(total('wood'),53);travel('camp');travel('forest');assert.ok(M.groundItems(game).length>0);action('pickupAll');assert.equal(total('wood'),53);
// Victory allows consumption without retaliation and grants loot once even when full.
base();game.inventory=[{id:'wood',count:48},{id:'medicine',count:2}];game.health=50;fight('boar',true);action('use:medicine');assert.equal(game.health,85);assert.equal(game.battle.round,1);action('claim');assert.equal(game.battle,null);assert.equal(total('meat'),2);assert.equal(total('leather'),1);assert.equal(total('bone'),1);assert.equal(act(game,'claim').changed,false);assert.ok(M.groundItems(game).length>0);
base();fight('boar',true);action('leaveLoot');assert.equal(count(game,'meat'),0);assert.equal(M.stackCount(M.groundItems(game),'meat'),2);travel('camp');travel('forest');action('pickupAll');assert.equal(count(game,'meat'),2);
// Each facility validates its own recipes and consumes warehouse materials once.
for(const recipe of C.RECIPES){
 base();game.chapter=4;game.inventory=[];game.warehouse=recipe.costs.map(s=>({id:s.id,count:s.count}));game.buildings=[{id:'bed',level:1},{id:'workbench',level:2},{id:'fire',level:1},{id:'medic',level:1},{id:'warehouse',level:1}];
 if(recipe.building){game.buildings=game.buildings.filter(b=>b.id!==recipe.building);if(recipe.level>1)game.buildings.push({id:recipe.building,level:recipe.level-1});}
 game.campfire=M.buildingLevel(game,'fire')>0;
 assert.equal(act(game,'craft:'+recipe.id+':wrong').changed,false);
 action('craft:'+recipe.id+':'+recipe.station);const warehouse=JSON.stringify(game.warehouse);assert.equal(act(game,'craft:'+recipe.id+':'+recipe.station).changed,false);for(let i=0;i<8;i++)action('tick');
 if(recipe.output)assert.equal(total(recipe.output),recipe.amount,recipe.id);else assert.equal(M.buildingLevel(game,recipe.building),recipe.level,recipe.id);
}
base();game.warehouse=[{id:'cloth',count:2},{id:'herb',count:2}];assert.notEqual(M.canCraft(game,C.recipeDef('bandage')),'');
base();game.warehouse=[{id:'fish',count:1},{id:'wood',count:1}];assert.notEqual(M.canCraft(game,C.recipeDef('cookFish')),'');
// Rest duration, midnight rollover and exact morning boundary.
base();game.hour=20;game.hunger=100;game.stamina=0;action('restMorning');assert.equal(game.day,2);assert.equal(game.hour,6);assert.equal(game.hunger,80);assert.equal(game.stamina,100);
base();game.hour=6;game.hunger=100;action('restMorning');assert.equal(game.day,2);assert.equal(game.hour,6);
base();game.hour=23;action('rest');assert.equal(game.day,2);assert.equal(game.hour,3);
// Equipped durability, ammunition, healing turns and permanent death remain functional.
base();gear('spear',1);gear('coat',1);fight();action('attack');assert.equal(game.weapon,'');assert.equal(game.armor,'');assert.equal(total('spear'),0);
base();gear('bow');action('withdraw:medicine:2');fight('bear');assert.equal(act(game,'attack').changed,false);game.inventory.push({id:'arrows',count:20});action('attack');assert.equal(count(game,'arrows'),19);const round=game.battle.round;action('use:medicine');assert.equal(game.battle.round,round+1);action('flee');
for(const enemy of C.ENEMIES){base();gear('bow');gear('leatherArmor');action('withdraw:medicine:2');game.inventory.push({id:'arrows',count:20});fight(enemy.id);while(game.battle.phase==='active'){action('attack');if(game.health<65&&game.battle.phase==='active')action('use:medicine');}action('claim');assert.equal(game.battle,null);}
base();fight('guardian');game.health=1;action('attack');assert.equal(game.ending,'dead');assert.equal(act(game,'use:medicine').changed,false);
console.log('PASS storage transfers, automatic deposit, overflow conservation, regional caches, independent equipment, victory consumption, all 28 recipes, station permissions, rest, 8 enemies, ammo, durability and death');
// New-game tutorial remains traversable with automatic storage and station-owned crafting.
game=newGame();
function finishStory(){while(game.story){const story=C.STORIES.find(s=>s.id===game.story);action(game.storyLine<story.lines.length-1?'storyNext':'storyChoice:0');}}
finishStory();action('guideNext');action('visit:1');action('packLast');travel('forest');action('explore');action('visit:2');action('use:berries');travel('camp');craft('fire');finishStory();
action('packLast');travel('coast');action('explore');travel('camp');craft('cookFish');craft('spear');action('equip:spear');if(game.stamina<25)action('rest');action('packLast');travel('forest');action('explore');assert.ok(game.battle.training);action('attack');action('use:medicine');action('flee');assert.equal(game.tutorial,17);action('uploaded');assert.equal(game.tutorial,18);
console.log('PASS fresh-game tutorial through warehouse preparation, camp auto-deposit, separate cooking/crafting, equipment and training battle');
// Camp treatment consumes warehouse stock first and leaves the combined count accurate.
base();game.inventory=[{id:'medicine',count:1}];game.health=30;
const availableBefore=M.supplyCount(game,'medicine');action('use:medicine');
assert.equal(M.supplyCount(game,'medicine'),availableBefore-1);assert.equal(count(game,'medicine'),1);assert.equal(game.health,65);
base();game.warehouse.push({id:'waterBottle',count:1});game.buildings.push({id:'collector',level:1});const waterBefore=M.supplyCount(game,'water');action('collectWater');assert.equal(M.supplyCount(game,'water'),waterBefore+4);assert.equal(M.capacity(game),50);
console.log('PASS combined camp supplies, warehouse treatment consumption and water container collection');

// Feedback reports the actual recovery and poison damage without duplicating items.
base();
game.health = 90;
game.poison = 2;
game.warehouse = [{ id: 'medicine', count: 1 }];
const recovery = action('use:medicine');
assert.match(recovery.message, /生命 \+10.*已解毒/);
assert.equal(total('medicine'), 0);
assert.equal(game.poison, 0);

base();
game.location = 'forest';
game.health = 40;
game.poison = 2;
const poison = action('catchBreath');
assert.match(poison.message, /中毒伤害：生命 −6.*毒性已消退/);
assert.equal(game.health, 34);
assert.equal(game.poison, 0);
