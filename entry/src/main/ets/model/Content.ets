export interface StackItem { id: string; count: number; }
export interface ItemDef { id: string; name: string; desc: string; kind: string; weight: number; food: number; heal: number; spirit: number; attack: number; defense: number; durability: number; icon: string; }
export interface PlaceDef { id: string; name: string; desc: string; image: string; x: number; y: number; hours: number; stamina: number; chapter: number; loot: StackItem[]; enemies: string[]; }
export interface EnemyDef { id: string; name: string; image: string; health: number; attack: number; defense: number; loot: StackItem[]; desc: string; }
export interface RecipeDef { station: string; stationLevel: number; id: string; name: string; desc: string; category: string; costs: StackItem[]; output: string; amount: number; hours: number; building: string; level: number; }
export interface StoryDef { id: string; title: string; speaker: string; lines: string[]; choices: string[]; }
export interface EventDef { id: string; title: string; text: string; choices: string[]; loot: StackItem[]; health: number; spirit: number; stamina: number; }
export interface GuideDef { title: string; text: string; focus: string; page: number; }

export const ITEMS: ItemDef[] = [
  {
    "id": "wood",
    "name": "木材",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "wood.png"
  },
  {
    "id": "stone",
    "name": "石块",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "stone.png"
  },
  {
    "id": "vines",
    "name": "藤条",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "vines.png"
  },
  {
    "id": "leaf",
    "name": "阔叶",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "leaf.png"
  },
  {
    "id": "ore",
    "name": "铁矿",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "ore.png"
  },
  {
    "id": "iron",
    "name": "铁锭",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "iron.svg"
  },
  {
    "id": "cloth",
    "name": "布料",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "cloth.svg"
  },
  {
    "id": "leather",
    "name": "兽皮",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "leather.png"
  },
  {
    "id": "bone",
    "name": "兽骨",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "bone.svg"
  },
  {
    "id": "resin",
    "name": "树脂",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "resin.svg"
  },
  {
    "id": "feather",
    "name": "羽毛",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "feather.svg"
  },
  {
    "id": "charcoal",
    "name": "木炭",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "charcoal.svg"
  },
  {
    "id": "rope",
    "name": "绳索",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "rope.png"
  },
  {
    "id": "plank",
    "name": "木板",
    "desc": "用于制作装备与修建营地。",
    "kind": "材料",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "plank.svg"
  },
  {
    "id": "berries",
    "name": "野生浆果",
    "desc": "酸甜的果实，恢复饱食。",
    "kind": "食物",
    "weight": 0,
    "food": 15,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "berries.svg"
  },
  {
    "id": "fish",
    "name": "鲜鱼",
    "desc": "需要在营火处烹饪。",
    "kind": "食物",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "fish.png"
  },
  {
    "id": "cookedFish",
    "name": "烤鱼",
    "desc": "烤熟的鱼，恢复饱食与精神。",
    "kind": "食物",
    "weight": 1,
    "food": 35,
    "heal": 0,
    "spirit": 5,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "cookedFish.svg"
  },
  {
    "id": "meat",
    "name": "生肉",
    "desc": "狩猎所得，需要烹饪。",
    "kind": "食物",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "meat.png"
  },
  {
    "id": "cookedMeat",
    "name": "烤肉",
    "desc": "恢复大量饱食。",
    "kind": "食物",
    "weight": 1,
    "food": 40,
    "heal": 0,
    "spirit": 5,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "cookedMeat.png"
  },
  {
    "id": "driedMeat",
    "name": "肉干",
    "desc": "耐储存的逃生补给，也可以直接食用。",
    "kind": "食物",
    "weight": 1,
    "food": 30,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "driedMeat.svg"
  },
  {
    "id": "water",
    "name": "淡水",
    "desc": "饮用可恢复少量饱食与精神。",
    "kind": "食物",
    "weight": 1,
    "food": 10,
    "heal": 0,
    "spirit": 5,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "water.png"
  },
  {
    "id": "herb",
    "name": "药草",
    "desc": "恢复少量生命并清除中毒。",
    "kind": "药品",
    "weight": 1,
    "food": 0,
    "heal": 10,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "herb.png"
  },
  {
    "id": "bandage",
    "name": "绷带",
    "desc": "处理伤口，恢复 20 点生命。",
    "kind": "药品",
    "weight": 1,
    "food": 0,
    "heal": 20,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "bandage.png"
  },
  {
    "id": "medicine",
    "name": "汤药",
    "desc": "恢复 35 点生命并清除中毒。",
    "kind": "药品",
    "weight": 1,
    "food": 0,
    "heal": 35,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "medicine.png"
  },
  {
    "id": "stoneKnife",
    "name": "石刀",
    "desc": "石片制成的简易武器。",
    "kind": "武器",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 6,
    "defense": 0,
    "durability": 25,
    "icon": "stoneKnife.png"
  },
  {
    "id": "spear",
    "name": "木矛",
    "desc": "保持距离的可靠近战武器。",
    "kind": "武器",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 11,
    "defense": 0,
    "durability": 40,
    "icon": "spear.svg"
  },
  {
    "id": "axe",
    "name": "石斧",
    "desc": "攻击力较高，采集森林时额外获得木材。",
    "kind": "武器",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 15,
    "defense": 0,
    "durability": 45,
    "icon": "axe.png"
  },
  {
    "id": "bow",
    "name": "猎弓",
    "desc": "消耗箭矢发动攻击。",
    "kind": "武器",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 21,
    "defense": 0,
    "durability": 55,
    "icon": "bow.png"
  },
  {
    "id": "arrows",
    "name": "箭矢",
    "desc": "装备猎弓时每次攻击消耗一支。",
    "kind": "材料",
    "weight": 0,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "arrows.png"
  },
  {
    "id": "coat",
    "name": "草编衣",
    "desc": "减少 3 点受到的伤害。",
    "kind": "防具",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 3,
    "durability": 45,
    "icon": "coat.svg"
  },
  {
    "id": "leatherArmor",
    "name": "皮甲",
    "desc": "减少 7 点受到的伤害。",
    "kind": "防具",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 7,
    "durability": 65,
    "icon": "leatherArmor.png"
  },
  {
    "id": "waterBottle",
    "name": "水袋",
    "desc": "在营地持有水袋时，每次集水获得4份淡水。",
    "kind": "工具",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "waterBottle.svg"
  },
  {
    "id": "torch",
    "name": "火把",
    "desc": "探索洞穴需要，进入探索消耗一支。",
    "kind": "工具",
    "weight": 1,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "torch.png"
  },
  {
    "id": "sail",
    "name": "船帆",
    "desc": "修复逃生船所需。",
    "kind": "关键",
    "weight": 0,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "sail.svg"
  },
  {
    "id": "repairKit",
    "name": "修理工具",
    "desc": "修复船体所需。",
    "kind": "关键",
    "weight": 0,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "repairKit.png"
  },
  {
    "id": "radioPart",
    "name": "无线电零件",
    "desc": "洞穴里发现的零件，揭开岛屿秘密。",
    "kind": "关键",
    "weight": 0,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "radioPart.svg"
  },
  {
    "id": "compass",
    "name": "旧罗盘",
    "desc": "遗迹里获得，指向沉船的航线。",
    "kind": "关键",
    "weight": 0,
    "food": 0,
    "heal": 0,
    "spirit": 0,
    "attack": 0,
    "defense": 0,
    "durability": 0,
    "icon": "compass.svg"
  }
];

export const PLACES: PlaceDef[] = [
  {
    "id": "camp",
    "name": "海岸营地",
    "desc": "休息、制作与准备补给的安全地带。",
    "image": "camp.jpg",
    "x": 23,
    "y": 77,
    "hours": 1,
    "stamina": 3,
    "chapter": 0,
    "loot": [],
    "enemies": []
  },
  {
    "id": "forest",
    "name": "原始森林",
    "desc": "木材与石块丰富，野兽在林间徘徊。",
    "image": "forest.jpg",
    "x": 38,
    "y": 60,
    "hours": 1,
    "stamina": 5,
    "chapter": 0,
    "loot": [
      {
        "id": "wood",
        "count": 3
      },
      {
        "id": "stone",
        "count": 1
      },
      {
        "id": "berries",
        "count": 2
      }
    ],
    "enemies": [
      "boar",
      "wolf"
    ]
  },
  {
    "id": "coast",
    "name": "潮汐海岸",
    "desc": "搜寻鲜鱼、漂流布料与淡水。",
    "image": "coast.jpg",
    "x": 62,
    "y": 81,
    "hours": 1,
    "stamina": 4,
    "chapter": 0,
    "loot": [
      {
        "id": "fish",
        "count": 2
      },
      {
        "id": "cloth",
        "count": 1
      },
      {
        "id": "water",
        "count": 1
      }
    ],
    "enemies": [
      "lizard"
    ]
  },
  {
    "id": "thicket",
    "name": "灌木丛",
    "desc": "藤条、药草与浆果，注意藏匿的毒蛇。",
    "image": "thicket.jpg",
    "x": 17,
    "y": 44,
    "hours": 1,
    "stamina": 5,
    "chapter": 0,
    "loot": [
      {
        "id": "vines",
        "count": 3
      },
      {
        "id": "herb",
        "count": 1
      },
      {
        "id": "berries",
        "count": 3
      },
      {
        "id": "leaf",
        "count": 2
      }
    ],
    "enemies": [
      "snake"
    ]
  },
  {
    "id": "lake",
    "name": "静水湖",
    "desc": "补充淡水与鲜鱼，湖畔有鳄鱼出没。",
    "image": "lake.jpg",
    "x": 57,
    "y": 47,
    "hours": 2,
    "stamina": 7,
    "chapter": 1,
    "loot": [
      {
        "id": "water",
        "count": 3
      },
      {
        "id": "fish",
        "count": 2
      },
      {
        "id": "resin",
        "count": 1
      }
    ],
    "enemies": [
      "crocodile"
    ]
  },
  {
    "id": "hills",
    "name": "风蚀丘陵",
    "desc": "采集铁矿、石块与羽毛。",
    "image": "hills.jpg",
    "x": 32,
    "y": 26,
    "hours": 2,
    "stamina": 8,
    "chapter": 1,
    "loot": [
      {
        "id": "ore",
        "count": 3
      },
      {
        "id": "stone",
        "count": 3
      },
      {
        "id": "feather",
        "count": 2
      }
    ],
    "enemies": [
      "wolf"
    ]
  },
  {
    "id": "cave",
    "name": "幽暗溶洞",
    "desc": "需要火把。洞穴深处藏着海难的线索。",
    "image": "cave.jpg",
    "x": 61,
    "y": 24,
    "hours": 2,
    "stamina": 8,
    "chapter": 2,
    "loot": [
      {
        "id": "ore",
        "count": 4
      },
      {
        "id": "stone",
        "count": 2
      }
    ],
    "enemies": [
      "bear"
    ]
  },
  {
    "id": "ruins",
    "name": "古代遗迹",
    "desc": "旧日记与罗盘指向最后的逃生航线。",
    "image": "ruins.jpg",
    "x": 80,
    "y": 40,
    "hours": 2,
    "stamina": 9,
    "chapter": 3,
    "loot": [
      {
        "id": "cloth",
        "count": 3
      },
      {
        "id": "iron",
        "count": 1
      },
      {
        "id": "leather",
        "count": 2
      }
    ],
    "enemies": [
      "tiger"
    ]
  },
  {
    "id": "wreck",
    "name": "搁浅沉船",
    "desc": "击退守卫，修复船体，准备离岛。",
    "image": "wreck.jpg",
    "x": 81,
    "y": 66,
    "hours": 2,
    "stamina": 9,
    "chapter": 4,
    "loot": [
      {
        "id": "plank",
        "count": 2
      },
      {
        "id": "cloth",
        "count": 2
      }
    ],
    "enemies": [
      "guardian"
    ]
  }
];

export const ENEMIES: EnemyDef[] = [
  {
    "id": "boar",
    "name": "小野猪",
    "image": "boar.jpg",
    "health": 32,
    "attack": 5,
    "defense": 0,
    "loot": [
      {
        "id": "meat",
        "count": 2
      },
      {
        "id": "leather",
        "count": 1
      },
      {
        "id": "bone",
        "count": 1
      }
    ],
    "desc": "会横冲直撞，适合练习战斗。"
  },
  {
    "id": "wolf",
    "name": "饥饿的狼",
    "image": "wolf.jpg",
    "health": 47,
    "attack": 8,
    "defense": 1,
    "loot": [
      {
        "id": "meat",
        "count": 2
      },
      {
        "id": "leather",
        "count": 2
      },
      {
        "id": "bone",
        "count": 1
      }
    ],
    "desc": "动作敏捷，小心连续扑咬。"
  },
  {
    "id": "snake",
    "name": "毒蛇",
    "image": "snake.jpg",
    "health": 30,
    "attack": 6,
    "defense": 0,
    "loot": [
      {
        "id": "herb",
        "count": 2
      },
      {
        "id": "leather",
        "count": 1
      }
    ],
    "desc": "咬伤可能中毒，用药草或汤药治疗。"
  },
  {
    "id": "lizard",
    "name": "岩蜥",
    "image": "lizard.jpg",
    "health": 26,
    "attack": 4,
    "defense": 1,
    "loot": [
      {
        "id": "meat",
        "count": 1
      },
      {
        "id": "leather",
        "count": 1
      }
    ],
    "desc": "藏身礁石的小型生物。"
  },
  {
    "id": "crocodile",
    "name": "湾鳄",
    "image": "crocodile.jpg",
    "health": 72,
    "attack": 11,
    "defense": 3,
    "loot": [
      {
        "id": "meat",
        "count": 3
      },
      {
        "id": "leather",
        "count": 3
      },
      {
        "id": "bone",
        "count": 2
      }
    ],
    "desc": "厚重鳞甲，准备武器再挑战。"
  },
  {
    "id": "bear",
    "name": "灰熊",
    "image": "bear.jpg",
    "health": 80,
    "attack": 12,
    "defense": 2,
    "loot": [
      {
        "id": "meat",
        "count": 4
      },
      {
        "id": "leather",
        "count": 3
      },
      {
        "id": "bone",
        "count": 2
      }
    ],
    "desc": "力量强大，防具能显著降低损失。"
  },
  {
    "id": "tiger",
    "name": "斑纹虎",
    "image": "tiger.jpg",
    "health": 90,
    "attack": 13,
    "defense": 2,
    "loot": [
      {
        "id": "meat",
        "count": 4
      },
      {
        "id": "leather",
        "count": 4
      },
      {
        "id": "bone",
        "count": 2
      }
    ],
    "desc": "遗迹附近的危险猎手。"
  },
  {
    "id": "guardian",
    "name": "暴怒的野猪王",
    "image": "guardian.jpg",
    "health": 112,
    "attack": 13,
    "defense": 3,
    "loot": [
      {
        "id": "meat",
        "count": 5
      },
      {
        "id": "leather",
        "count": 4
      },
      {
        "id": "bone",
        "count": 3
      }
    ],
    "desc": "盘踞沉船的最后威胁，推荐皮甲与猎弓。"
  }
];

export const RECIPES: RecipeDef[] = [
  {
    "id": "fire",
    "name": "搭建营火",
    "desc": "解锁烹饪，降低夜间精神损耗。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 6
      },
      {
        "id": "stone",
        "count": 2
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 1,
    "building": "fire",
    "level": 1,
    "station": "fire",
    "stationLevel": 1
  },
  {
    "id": "collector",
    "name": "集水设施",
    "desc": "在营地收集淡水，每次收集耗时 1 小时。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 5
      },
      {
        "id": "vines",
        "count": 3
      },
      {
        "id": "leaf",
        "count": 2
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 1,
    "building": "collector",
    "level": 1,
    "station": "collector",
    "stationLevel": 1
  },
  {
    "id": "medic",
    "name": "医药台",
    "desc": "解锁汤药制作，用药草处理伤口和中毒。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 5
      },
      {
        "id": "stone",
        "count": 3
      },
      {
        "id": "herb",
        "count": 2
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 1,
    "building": "medic",
    "level": 1,
    "station": "medic",
    "stationLevel": 1
  },
  {
    "id": "fence",
    "name": "营地栅栏",
    "desc": "安心休息，额外恢复精神。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 8
      },
      {
        "id": "vines",
        "count": 4
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 1,
    "building": "fence",
    "level": 1,
    "station": "fence",
    "stationLevel": 1
  },
  {
    "id": "bed2",
    "name": "升级藤木床",
    "desc": "休息恢复更多体力与生命。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 6
      },
      {
        "id": "vines",
        "count": 4
      },
      {
        "id": "cloth",
        "count": 2
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 1,
    "building": "bed",
    "level": 2,
    "station": "bed",
    "stationLevel": 1
  },
  {
    "id": "workbench2",
    "name": "升级工作台",
    "desc": "解锁修理工具与皮甲。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 8
      },
      {
        "id": "stone",
        "count": 4
      },
      {
        "id": "iron",
        "count": 1
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 1,
    "building": "workbench",
    "level": 2,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "rope",
    "name": "编织绳索",
    "desc": "编织绳索所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "vines",
        "count": 2
      }
    ],
    "output": "rope",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "plank",
    "name": "加工木板",
    "desc": "加工木板所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 2
      }
    ],
    "output": "plank",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "stoneKnife",
    "name": "制作石刀",
    "desc": "制作石刀所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "stone",
        "count": 2
      },
      {
        "id": "vines",
        "count": 1
      }
    ],
    "output": "stoneKnife",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "spear",
    "name": "制作木矛",
    "desc": "制作木矛所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 2
      },
      {
        "id": "stone",
        "count": 1
      }
    ],
    "output": "spear",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "axe",
    "name": "制作石斧",
    "desc": "制作石斧所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 3
      },
      {
        "id": "stone",
        "count": 3
      },
      {
        "id": "rope",
        "count": 1
      }
    ],
    "output": "axe",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "bow",
    "name": "制作猎弓",
    "desc": "制作猎弓所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 4
      },
      {
        "id": "rope",
        "count": 2
      },
      {
        "id": "leather",
        "count": 1
      }
    ],
    "output": "bow",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "arrows",
    "name": "制作箭矢",
    "desc": "制作箭矢所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 1
      },
      {
        "id": "stone",
        "count": 1
      },
      {
        "id": "feather",
        "count": 1
      }
    ],
    "output": "arrows",
    "amount": 6,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "coat",
    "name": "编织草衣",
    "desc": "编织草衣所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "leaf",
        "count": 4
      },
      {
        "id": "vines",
        "count": 3
      }
    ],
    "output": "coat",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "leatherArmor",
    "name": "缝制皮甲",
    "desc": "缝制皮甲所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "leather",
        "count": 5
      },
      {
        "id": "rope",
        "count": 2
      },
      {
        "id": "cloth",
        "count": 2
      }
    ],
    "output": "leatherArmor",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 2
  },
  {
    "id": "waterBottle",
    "name": "制作水袋",
    "desc": "制作水袋所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "leather",
        "count": 2
      },
      {
        "id": "rope",
        "count": 1
      }
    ],
    "output": "waterBottle",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "torch",
    "name": "制作火把",
    "desc": "制作火把所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 1
      },
      {
        "id": "resin",
        "count": 1
      }
    ],
    "output": "torch",
    "amount": 2,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "bandage",
    "name": "制作绷带",
    "desc": "制作绷带所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "cloth",
        "count": 1
      },
      {
        "id": "herb",
        "count": 1
      }
    ],
    "output": "bandage",
    "amount": 2,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "medic",
    "stationLevel": 1
  },
  {
    "id": "medicine",
    "name": "熬制汤药",
    "desc": "熬制汤药所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "herb",
        "count": 2
      },
      {
        "id": "water",
        "count": 1
      }
    ],
    "output": "medicine",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "medic",
    "stationLevel": 1
  },
  {
    "id": "iron",
    "name": "冶炼铁锭",
    "desc": "冶炼铁锭所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "ore",
        "count": 2
      },
      {
        "id": "wood",
        "count": 2
      }
    ],
    "output": "iron",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "fire",
    "stationLevel": 1
  },
  {
    "id": "cookFish",
    "name": "烤鱼",
    "desc": "烤鱼所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "fish",
        "count": 1
      },
      {
        "id": "wood",
        "count": 1
      }
    ],
    "output": "cookedFish",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "fire",
    "stationLevel": 1
  },
  {
    "id": "cookMeat",
    "name": "烤肉",
    "desc": "烤肉所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "meat",
        "count": 1
      },
      {
        "id": "wood",
        "count": 1
      }
    ],
    "output": "cookedMeat",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "fire",
    "stationLevel": 1
  },
  {
    "id": "driedMeat",
    "name": "制作肉干",
    "desc": "制作肉干所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "meat",
        "count": 2
      },
      {
        "id": "wood",
        "count": 1
      }
    ],
    "output": "driedMeat",
    "amount": 2,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "fire",
    "stationLevel": 1
  },
  {
    "id": "sail",
    "name": "缝制船帆",
    "desc": "缝制船帆所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "cloth",
        "count": 6
      },
      {
        "id": "rope",
        "count": 2
      }
    ],
    "output": "sail",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 1
  },
  {
    "id": "repairKit",
    "name": "制作修理工具",
    "desc": "制作修理工具所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "iron",
        "count": 2
      },
      {
        "id": "wood",
        "count": 3
      },
      {
        "id": "rope",
        "count": 1
      }
    ],
    "output": "repairKit",
    "amount": 1,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "workbench",
    "stationLevel": 2
  },
  {
    "id": "charcoal",
    "name": "烧制木炭",
    "desc": "烧制木炭所需材料如下。",
    "category": "制作",
    "costs": [
      {
        "id": "wood",
        "count": 2
      }
    ],
    "output": "charcoal",
    "amount": 2,
    "hours": 1,
    "building": "",
    "level": 0,
    "station": "fire",
    "stationLevel": 1
  },
  {
    "id": "warehouse2",
    "name": "升级仓库至2级",
    "desc": "扩大营地仓储容量。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 12
      },
      {
        "id": "stone",
        "count": 6
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 2,
    "building": "warehouse",
    "level": 2,
    "station": "warehouse",
    "stationLevel": 1
  },
  {
    "id": "warehouse3",
    "name": "升级仓库至3级",
    "desc": "扩大营地仓储容量。",
    "category": "建筑",
    "costs": [
      {
        "id": "wood",
        "count": 24
      },
      {
        "id": "stone",
        "count": 12
      }
    ],
    "output": "",
    "amount": 1,
    "hours": 2,
    "building": "warehouse",
    "level": 3,
    "station": "warehouse",
    "stationLevel": 2
  }
];

export const STORIES: StoryDef[] = [
  {
    "id": "awakening",
    "title": "序章 · 海潮之后",
    "speaker": "幸存者",
    "lines": [
      "最后的记忆，是船身断裂的声音。",
      "醒来时，口袋里的日记已经被海水浸透。远处只有树林和潮声。",
      "先活下来。收集物资，生起火，再寻找其他幸存者。"
    ],
    "choices": [
      "带上急救物资",
      "带上应急口粮"
    ]
  },
  {
    "id": "fire",
    "title": "第一章 · 第一束火光",
    "speaker": "日记",
    "lines": [
      "火焰升起时，岛屿第一次不再显得那么陌生。",
      "潮水送来一张破损的航海记录。上面写着：山洞、旧营地、向东的航线。",
      "深入岛屿之前，我需要一件武器，也需要学会面对野兽。"
    ],
    "choices": [
      "谨慎准备防护",
      "优先补充食物"
    ]
  },
  {
    "id": "hunt",
    "title": "第二章 · 猎人的足迹",
    "speaker": "幸存者",
    "lines": [
      "第一场真正的狩猎结束了。森林里还留着另一串脚印。",
      "那个人似乎去了北面的溶洞。我得带一支火把。"
    ],
    "choices": [
      "追查海难线索"
    ]
  },
  {
    "id": "cave",
    "title": "第三章 · 静默电波",
    "speaker": "洞穴中的纸条",
    "lines": [
      "洞里有一套锈蚀的无线电，和一页写着坐标的日记。",
      "“这里的无线电无法呼救。东面的遗迹有罗盘，海边有一条尚能修复的船。”",
      "我把零件收好，决定去遗迹寻找出口。"
    ],
    "choices": [
      "留下药品帮助后来者",
      "带走所有补给"
    ]
  },
  {
    "id": "ruins",
    "title": "第四章 · 东面的海",
    "speaker": "航海日志",
    "lines": [
      "遗迹深处，一个旧罗盘仍在微微转动。",
      "日志记录了躲避暗礁的路线，船帆的缝制方法也画在背面。",
      "找到搁浅的船，修复船身，准备足够的食物与淡水。"
    ],
    "choices": [
      "记下航线"
    ]
  },
  {
    "id": "wreck",
    "title": "第五章 · 最后的准备",
    "speaker": "幸存者",
    "lines": [
      "守在船边的野兽终于退去。海水正在上涨。",
      "船还可以修好。木板、绳索、船帆和修理工具，一样都不能少。"
    ],
    "choices": [
      "开始修复计划"
    ]
  },
  {
    "id": "escape",
    "title": "终章 · 潮汐之外",
    "speaker": "幸存者",
    "lines": [
      "帆被海风撑开，岛屿在身后一点点缩小。",
      "我不知道前面会遇到什么。但这一次，方向由我自己决定。",
      "日记的最后一页写着：活下去，然后回家。"
    ],
    "choices": [
      "完成这段旅程"
    ]
  }
];

export const EVENTS: EventDef[] = [
  {
    "id": "event0",
    "title": "漂流木箱",
    "text": "一只木箱被树根卡住，也许还有能用的东西。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "cloth",
        "count": 2
      },
      {
        "id": "wood",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 3,
    "stamina": 0
  },
  {
    "id": "event1",
    "title": "林间果丛",
    "text": "枝叶间挂满了成熟的果实。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "berries",
        "count": 4
      }
    ],
    "health": 0,
    "spirit": 2,
    "stamina": 0
  },
  {
    "id": "event2",
    "title": "药草芬芳",
    "text": "石缝里生长着能处理伤口的药草。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "herb",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 0,
    "stamina": 0
  },
  {
    "id": "event3",
    "title": "清澈泉眼",
    "text": "一线清水从岩壁流下。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "water",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 4,
    "stamina": 5
  },
  {
    "id": "event4",
    "title": "破损箭袋",
    "text": "落叶下埋着一只旧箭袋。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "arrows",
        "count": 4
      },
      {
        "id": "feather",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 0,
    "stamina": 0
  },
  {
    "id": "event5",
    "title": "海鸟掠过",
    "text": "海鸟飞向远方，至少这里还有生命。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "feather",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 8,
    "stamina": 0
  },
  {
    "id": "event6",
    "title": "突如其来的雨",
    "text": "阵雨打湿衣服，却也带来了淡水。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "water",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": -4,
    "stamina": -3
  },
  {
    "id": "event7",
    "title": "荆棘小径",
    "text": "狭窄小径的另一边散落着物资。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "vines",
        "count": 3
      },
      {
        "id": "cloth",
        "count": 1
      }
    ],
    "health": -6,
    "spirit": 0,
    "stamina": 0
  },
  {
    "id": "event8",
    "title": "遗弃营地",
    "text": "熄灭的火堆旁还留着半截绳索。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "rope",
        "count": 1
      },
      {
        "id": "charcoal",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 3,
    "stamina": 0
  },
  {
    "id": "event9",
    "title": "岩壁矿脉",
    "text": "石壁上反射出金属的光泽。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "ore",
        "count": 2
      },
      {
        "id": "stone",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 0,
    "stamina": -4
  },
  {
    "id": "event10",
    "title": "树脂痕迹",
    "text": "老树的伤口流出黏稠树脂。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "resin",
        "count": 2
      }
    ],
    "health": 0,
    "spirit": 0,
    "stamina": 0
  },
  {
    "id": "event11",
    "title": "旧布包",
    "text": "布包里还有一些干燥的口粮。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "driedMeat",
        "count": 1
      },
      {
        "id": "bandage",
        "count": 1
      }
    ],
    "health": 0,
    "spirit": 5,
    "stamina": 0
  },
  {
    "id": "event12",
    "title": "安静的黄昏",
    "text": "你坐下看着夕阳，短暂忘记了恐惧。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [],
    "health": 0,
    "spirit": 10,
    "stamina": 8
  },
  {
    "id": "event13",
    "title": "脚下落石",
    "text": "落石划伤手臂，碎石里也露出了矿石。",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [
      {
        "id": "ore",
        "count": 1
      }
    ],
    "health": -8,
    "spirit": -2,
    "stamina": 0
  },
  {
    "id": "event14",
    "title": "曾经的留言",
    "text": "石上刻着：“别放弃，东面的海会带你回家。”",
    "choices": [
      "停下查看",
      "保持警惕，继续前进"
    ],
    "loot": [],
    "health": 0,
    "spirit": 12,
    "stamina": 0
  }
];

export const GUIDE: GuideDef[] = [
  {
    "title": "认识自己的状态",
    "text": "上方依次显示生命、饱食、精神和体力。饥饿会损失生命，夜晚会消耗精神。",
    "focus": "status",
    "page": 0
  },
  {
    "title": "打开地图",
    "text": "点击底部“地图”，看看岛上的道路与地点。",
    "focus": "map",
    "page": 1
  },
  {
    "title": "前往森林",
    "text": "选中原始森林，确认移动。人物标记会沿路线前进。",
    "focus": "travel:forest",
    "page": 1
  },
  {
    "title": "第一次采集",
    "text": "到达后打开场景，点击“探索与采集”，收集搭建营火的材料。",
    "focus": "explore",
    "page": 1
  },
  {
    "title": "查看行囊",
    "text": "打开行囊，查看刚获得的物品。",
    "focus": "bag",
    "page": 2
  },
  {
    "title": "补充食物",
    "text": "选中浆果并食用，补充饱食。",
    "focus": "use:berries",
    "page": 2
  },
  {
    "title": "带物资回营地",
    "text": "在地图上选中营地并返回。",
    "focus": "travel:camp",
    "page": 1
  },
  {
    "title": "搭建营火",
    "text": "点击营地半透明的营火，使用仓库中的木材 ×6、石块 ×2 建造。",
    "focus": "craft:fire",
    "page": 0
  },
  {
    "title": "前往海岸",
    "text": "沿地图路线前往潮汐海岸。",
    "focus": "travel:coast",
    "page": 1
  },
  {
    "title": "寻找鲜鱼",
    "text": "探索海岸，带回鲜鱼和漂流布料。",
    "focus": "explore",
    "page": 1
  },
  {
    "title": "烹饪第一餐",
    "text": "回营地后点击营火，使用仓库中的鲜鱼烹饪。",
    "focus": "craft:cookFish",
    "page": 0
  },
  {
    "title": "制作木矛",
    "text": "点击工作台，用木材 ×2、石块 ×1 制作木矛。",
    "focus": "craft:spear",
    "page": 0
  },
  {
    "title": "装备武器",
    "text": "打开底部装备页，选择仓库或行囊中的木矛并装备。",
    "focus": "equip:spear",
    "page": 4
  },
  {
    "title": "接近野兽",
    "text": "回到森林并探索，开始一场安全教学战斗。",
    "focus": "explore",
    "page": 1
  },
  {
    "title": "学习攻击",
    "text": "点击攻击。注意敌人的反击和武器耐久。",
    "focus": "attack",
    "page": 1
  },
  {
    "title": "战斗治疗",
    "text": "使用汤药恢复生命，治疗也会消耗一个回合。",
    "focus": "use:medicine",
    "page": 1
  },
  {
    "title": "练习撤退",
    "text": "点击逃跑，教学战斗保证撤退成功。也可以击败对手。",
    "focus": "flee",
    "page": 1
  },
  {
    "title": "保存旅程",
    "text": "在手记页登录并上传进度。暂时离线时可以稍后完成。",
    "focus": "upload",
    "page": 3
  }
];

export function itemDef(id: string): ItemDef { return ITEMS.find((item: ItemDef) => item.id === id) || ITEMS[0]; }
export function placeDef(id: string): PlaceDef { return PLACES.find((place: PlaceDef) => place.id === id) || PLACES[0]; }
export function enemyDef(id: string): EnemyDef { return ENEMIES.find((enemy: EnemyDef) => enemy.id === id) || ENEMIES[0]; }
export function recipeDef(id: string): RecipeDef { return RECIPES.find((recipe: RecipeDef) => recipe.id === id) || RECIPES[0]; }
