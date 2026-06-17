import xml.etree.ElementTree as ET
import re
from pathlib import Path

svg_path = Path(r'E:\Android xiangmu\school_life\assets\images\新建 文本文档.svg')
out_dir = Path(r'E:\Android xiangmu\school_life\assets\icons')
out_dir.mkdir(parents=True, exist_ok=True)

for f in out_dir.glob('icon_*.svg'):
    f.unlink()

tree = ET.parse(str(svg_path))
root = tree.getroot()

paths = []
for elem in root.findall('.//{http://www.w3.org/2000/svg}path'):
    d = elem.get('d', '')
    fill = elem.get('fill', '#000')
    if d.strip() == 'M0 0h628v628H0z':
        continue
    m = re.search(r'[Mm]\s*([-+]?\d*\.?\d+)[,\s]+([-+]?\d*\.?\d+)', d)
    if not m:
        continue
    sx, sy = float(m.group(1)), float(m.group(2))
    paths.append({'d': d, 'fill': fill, 'sx': sx, 'sy': sy})

print(f'Found {len(paths)} paths')

# Group by starting point proximity
M = 20
parent = list(range(len(paths)))

def find(i):
    while parent[i] != i:
        parent[i] = parent[parent[i]]
        i = parent[i]
    return i

def union(i, j):
    ri, rj = find(i), find(j)
    if ri != rj:
        parent[rj] = ri

for i in range(len(paths)):
    for j in range(i + 1, len(paths)):
        if abs(paths[i]['sx'] - paths[j]['sx']) < M and \
           abs(paths[i]['sy'] - paths[j]['sy']) < M:
            union(i, j)

groups = {}
for i in range(len(paths)):
    r = find(i)
    groups.setdefault(r, []).append(i)

group_list = list(groups.values())
print(f'Grouped into {len(group_list)} icons')

# Compute bounding box: starting position range + padding
def group_bbox(indices):
    sxs = [paths[i]['sx'] for i in indices]
    sys = [paths[i]['sy'] for i in indices]
    PAD = 30  # generous padding to cover icon extent
    return (min(sxs) - PAD, min(sys) - PAD, max(sxs) + PAD, max(sys) + PAD)

# Sort by position
group_list.sort(key=lambda indices: (
    group_bbox(indices)[1],
    group_bbox(indices)[0],
))

for idx, indices in enumerate(group_list):
    x1, y1, x2, y2 = group_bbox(indices)
    w = x2 - x1
    h = y2 - y1

    svg_parts = []
    for i in sorted(indices, key=lambda i: paths[i]['sy']):
        svg_parts.append(
            f'  <path fill="{paths[i]["fill"]}" d="{paths[i]["d"]}"/>'
        )
    svg_body = '\n'.join(svg_parts)

    svg_content = (
        f'<svg xmlns="http://www.w3.org/2000/svg"'
        f' width="{w:.0f}" height="{h:.0f}"'
        f' viewBox="{x1:.0f} {y1:.0f} {w:.0f} {h:.0f}">\n'
        f'{svg_body}\n'
        f'</svg>'
    )

    fn = out_dir / f'icon_{idx:02d}.svg'
    fn.write_text(svg_content, encoding='utf-8')
    cx = (x1 + x2) / 2
    cy = (y1 + y2) / 2
    print(f'  [{idx:02d}] icon_{idx:02d}.svg  center=({cx:.0f},{cy:.0f})  size={w:.0f}x{h:.0f}  paths={len(indices)}')

print(f'\nDone! {len(group_list)} icons saved to {out_dir}')