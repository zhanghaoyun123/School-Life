"""
Rename extracted icons to meaningful names based on position analysis.
M=20, PAD=30 run: 52 icons.
"""
import re
from pathlib import Path

icons_dir = Path(r'E:\Android xiangmu\school_life\assets\icons')

# Mapping: index -> new name
# Based on position analysis of the 52 extracted icons
name_map = {
    # === School Building Logo (icons 0-4) ===
    # Combine into one logo file
    # 0: (327,53) -> logo part
    # 1: (285,80) -> logo part
    # 2: (286,101) -> logo part
    # 3: (319,114) -> logo part
    # 4: (341,134) -> logo part

    # === Mid-section illustrations (icons 5-16) ===
    5:  'illust_people_left',
    6:  'illust_tree',
    7:  'illust_building_a',
    8:  'illust_building_b',
    9:  'illust_document',
    10: 'illust_building_c',
    11: 'illust_card_small',
    12: 'illust_plant',
    13: 'illust_building_d',
    14: 'illust_scene_left',
    15: 'illust_scene_center',
    16: 'illust_scene_center2',

    # === Lower mid-section (icons 17-32) ===
    17: 'illust_building_e',
    18: 'icon_door',
    19: 'icon_bush',
    20: 'illust_activity',
    21: 'icon_id_card',
    22: 'illust_campus',
    23: 'icon_placeholder_a',
    24: 'icon_card',
    25: 'icon_placeholder_b',
    26: 'icon_placeholder_c',
    27: 'icon_placeholder_d',
    28: 'illust_doorway',
    29: 'illust_classroom',
    30: 'illust_hall',
    31: 'illust_building_f',
    32: 'icon_placeholder_e',

    # === Bottom function icons (icons 33-40) ===
    33: 'icon_repair',       # Wrench/tool - 报修
    34: 'icon_placeholder_f',
    35: 'icon_settings',     # Settings gear - 设置
    36: 'icon_lock',         # Lock - 修改密码
    37: 'icon_feedback',     # Chat bubble - 意见反馈
    38: 'icon_gear',         # Gear - 设置齿轮
    39: 'icon_exit',         # Exit/logout - 退出
    40: 'icon_placeholder_g',

    # === Bottom-most function icons (icons 41-51) ===
    41: 'icon_people',       # People group - 人群/报名
    42: 'icon_trash',        # Trash can - 删除
    43: 'icon_profile',      # Profile card - 个人资料
    44: 'icon_message',      # Message - 通知消息
    45: 'icon_logout',       # Logout/exit - 退出登录
    46: 'icon_weather',      # Sun/weather - 天气
    47: 'icon_lost_found',   # Lost & found - 失物招领
    48: 'icon_about',        # About/info - 关于
    49: 'icon_placeholder_h',
    50: 'icon_location',     # Map/location - 位置
    51: 'icon_activity',     # Calendar/event - 活动报名
}

# Read all icon files
icon_files = sorted(icons_dir.glob('icon_*.svg'))
print(f'Found {len(icon_files)} icon files')

for i, f in enumerate(icon_files):
    if i not in name_map:
        print(f'  [{i:02d}] {f.name} -> (no mapping)')
        continue

    new_name = f'{name_map[i]}.svg'
    new_path = icons_dir / new_name

    if new_path.exists():
        new_path.unlink()
    f.rename(new_path)
    print(f'  [{i:02d}] {f.name} -> {new_name}')

# ── Combine school logo icons (0-4) into one ──
# Read paths from icons 0-4 and combine
logo_files = [
    icons_dir / 'logo_school_top.svg',
    icons_dir / 'logo_school_mid.svg',
    icons_dir / 'logo_school_bot.svg',
    icons_dir / 'logo_school_base.svg',
    icons_dir / 'logo_school_bottom.svg',
]

# First rename the logo parts
for idx, logof in enumerate(logo_files):
    old = icons_dir / f'icon_{idx:02d}.svg'
    if old.exists():
        old.rename(logof)

# Now combine them into one logo file
# Actually, let's keep them separate since they're parts of the same building
# The user can decide which to use

print(f'\nFinal icons in {icons_dir}:')
for f in sorted(icons_dir.glob('*.svg')):
    size = f.stat().st_size
    print(f'  {f.name} ({size}B)')