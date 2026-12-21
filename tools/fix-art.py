"""Replace broken atlas crops with small, explicit vector inventory illustrations."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[1]
art = root / 'entry/src/main/resources/rawfile/game'
icons = {
'iron': '<path fill="#8b9290" d="M18 59 36 30 87 30 105 60 85 82 33 82Z"/><path fill="#c2c4bb" d="M36 30 87 30 71 58 18 59Z"/><path d="m71 58 14 24m-14-24 34 2"/>',
'cloth': '<path fill="#bfb397" d="M21 28 81 24 102 72 40 83Z"/><path fill="#d2c5a8" d="m21 28 18 47 63-3M32 30l18 42m-7-44 18 42m-6-44 18 42"/><path d="m39 75 1 8m11-10 2 8m9-10 3 8m9-10 3 7"/>',
'resin': '<path fill="#9c7543" d="M27 68 30 49 46 43 55 25 68 34 72 52 93 63 87 82 47 86Z"/><path fill="#c6a168" d="m32 53 17-6 9-17 8 24-16 14Z"/><path d="m50 68 2 15m14-26 15 18"/>',
'feather': '<path fill="#c3bca8" d="M30 82C24 48 63 14 96 21 94 54 68 80 30 82Z"/><path d="m21 93 67-63M36 77l-2-18m13 7-2-20m14 9-1-20m11 10 1-18M46 68l19 2m-7-14 22-1"/>',
'charcoal': '<path fill="#494844" d="m17 66 10-24 22 3 11-17 26 9 17 31-20 17-39-3Z"/><path stroke="#8a867b" d="m27 42 17 23 5-20m-5 20 0 17m16-54 9 26 17-17m-17 17 14 31m-14-31 34 14"/>',
'plank': '<path fill="#9a8467" d="m15 47 72-20 20 15-75 25Z"/><path fill="#79664e" d="m15 47 17 20 75-25v19L33 86 15 67Z"/><path d="m32 67 1 19m-6-35 58-17m-43 23 51-15m-48 34 47-16"/>',
'berries': '<path fill="#777b54" d="M61 48C38 38 38 23 42 21c17 0 26 11 26 25 5-17 17-20 29-17-3 15-17 21-30 20Z"/><path d="m60 50 9-31"/><g fill="#7e5050"><circle cx="43" cy="60" r="15"/><circle cx="67" cy="56" r="16"/><circle cx="80" cy="75" r="15"/><circle cx="54" cy="80" r="16"/></g><path stroke="#c79987" d="m39 55 4-3m20-2 4-2m-17 28 4-2m22-4 3-1"/>',
'cookedFish': '<path fill="#a2875e" d="M24 60C39 32 76 30 95 51l16-13-2 34-18-9C71 87 37 83 24 60Z"/><circle cx="38" cy="55" r="3" fill="#34352e"/><path d="m54 44-9 27m25-28-9 31m24-25-8 20"/>',
'driedMeat': '<path fill="#705046" d="m27 38 18-11 8 16-8 38-19-1Zm27-2 19-9 6 17-7 37-23-2Zm29 7 13-6 9 17-6 30-21-5Z"/><path stroke="#b59476" d="m35 44-5 29m32-31-7 29m34-20-5 23"/><path d="m22 28 79-4"/>',
'spear': '<path stroke="#766147" stroke-width="8" d="m22 94 63-65"/><path fill="#a6a69b" d="m73 36 6-18 25-10-9 26-17 8Z"/><path d="m73 35 8 8m-12-3 8 8m-12-3 7 7"/>',
'coat': '<path fill="#92906a" d="m40 22 15 9 14-9 18 13 18 23-19 12-7-12 4 34H29l5-34-11 13-16-15 19-23Z"/><path d="m42 24 14 21 13-22m-13 22v43M33 50l45 29M31 64l47-14M32 78l42-46"/>',
'waterBottle': '<path fill="#9c9279" d="M48 18h24v20c16 9 19 20 18 40-1 17-58 17-60 0-1-20 3-31 18-40Z"/><path fill="#665940" d="M45 13h30v12H45Z"/><path d="M37 51c15 7 33 7 46 0M36 75c14 7 32 7 48 0m-34-38 5 49m14-49-5 49"/>',
'sail': '<path fill="#d1c4a5" d="M25 16 99 78 30 89Z"/><path d="m25 16 5 73m0-35 40 29M29 38l44 18m-42 9 56 10"/><path stroke="#7c6b4c" d="m20 13 5 84"/>',
'compass': '<circle fill="#a08e65" cx="60" cy="58" r="35"/><circle fill="#d3c9ac" cx="60" cy="58" r="27"/><path fill="#72534a" d="m60 35 9 27-9-4-9-4Z"/><path fill="#8d9388" d="m60 81-9-27 9 4 9 4Z"/><path d="M55 23v-9h10v9M60 33v5m0 41v5m-27-26h6m42 0h6"/>',
'bone': '<path fill="#c2b9a0" d="M27 67c-15 0-17-16-7-21-4-13 10-22 19-10l43 26c11-9 24 0 18 12 10 13-6 25-16 13L36 60c0 5-4 8-9 7Z"/>',
'radioPart': '<path fill="#777f6a" d="m27 27 66 9-8 49-66-9Z"/><path fill="#454940" d="m44 42 24 3-3 22-25-3Z"/><path stroke="#c0b18b" d="m31 35 10 2m31 6 13 2m-9 14 11 1M30 68l7-18m31 23 10 2M48 35l2-6m12 9 1-7m-16 38-1 9m13-7-1 10"/>',
}
for name, shapes in icons.items():
    (art / f'{name}.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="120" height="104" viewBox="0 0 120 104"><g stroke="#494337" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round" fill="none">'+shapes+'</g></svg>', encoding='utf-8')
content = root / 'entry/src/main/ets/model/Content.ets'
text = content.read_text(encoding='utf-8')
for name in icons:
    text = text.replace(f'"icon": "{name}.png"', f'"icon": "{name}.svg"')
content.write_text(text, encoding='utf-8')
for level in [2, 3]:
    shapes = '<path fill="#776448" d="M16 20 27 17 31 89 19 92Zm65-3 11 3-3 72-12-3Z"/><path fill="#9a8260" d="m13 17 82 0 2 13-86 0Z"/><path d="m21 34 4 47m59-47-3 47m-62-60 70 3"/>'
    if level == 3:
        shapes += '<path fill="#756c58" d="m27 40 53 0-3 49H30Z"/><path d="m44 41 0 45m18-45v45m-33-38 48 32m0-32-47 32"/><path stroke="#b0a68b" stroke-width="5" d="m28 47 50 0m-48 33 46 0"/>'
    (art / f'warehouse{level}.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="108" height="108" viewBox="0 0 108 108"><g stroke="#423b30" stroke-width="2" stroke-linejoin="round" fill="none">'+shapes+'</g></svg>', encoding='utf-8')
