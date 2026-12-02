"""Free appearance edits. Keep purchase identity, valuation and stickers intact."""
from copy import deepcopy
from functools import lru_cache
import gzip
import hashlib
import json
import math


@lru_cache(maxsize=1)
def catalog():
    from cs2career.paths import data_file
    with gzip.open(data_file('appearance_catalog.json.gz'), 'rt', encoding='utf-8') as handle:
        return json.load(handle)


def _item(state, ident):
    from tools.career3d_skin_tools import _item as find
    return find(state, ident)


def fingerprint(item):
    return hashlib.sha256(json.dumps(item, sort_keys=True, ensure_ascii=False,
                                    allow_nan=False, separators=(',', ':')).encode()).hexdigest()


def read(state, action, query):
    data = catalog()
    if action == 'catalog':
        try:
            definition = int((query.get('def') or ['0'])[0])
        except ValueError:
            raise ValueError('请选择有效的武器。') from None
        return {'finishes': [dict(r, name=r.get('name_zh') or r.get('name_en'))
                             for r in data['items'].values() if r['def'] == definition],
                'base': data['bases'].get(str(definition)), 'image_base_url': data['image_base_url']}
    ident = (query.get('id') or [''])[0]
    item = _item(state, ident)
    from cs2career.career.skins import _item_core
    return {'item': {**deepcopy(item), **_item_core(item)}, 'expected_hash': fingerprint(item),
            'revision': int(state.career.incident_state.get('career3d_service', {}).get('revision', 0))}


def save(state, body):
    from .business import guard_revision
    from .start import requires_creation
    if requires_creation(state):
        raise ValueError('请先创建生涯。')
    guard_revision(state, body)
    item = _item(state, body.get('id'))
    if fingerprint(item) != body.get('expected_hash'):
        raise ValueError('外观已变化，请重新打开编辑器。')
    from cs2career.career.skins import _item_core
    core = _item_core(item)
    paint, seed, wear = body.get('paint'), body.get('seed'), body.get('wear')
    if type(paint) is not int or type(seed) is not int or not 0 <= seed <= 1000:
        raise ValueError('涂装编号必须是整数，模板编号须为 0 至 1000。')
    finish = catalog()['items'].get(f"{core['def']}:{paint}")
    if not finish:
        raise ValueError('所选涂装不属于这把武器。')
    lo = finish.get('wear_min') if finish.get('wear_min') is not None else 0
    hi = finish.get('wear_max') if finish.get('wear_max') is not None else 1
    if type(wear) not in (int, float) or not math.isfinite(wear) or not lo <= wear <= hi:
        raise ValueError(f'这款涂装的磨损须在 {lo} 至 {hi} 之间。')
    from cs2career.career.skins import sticker_catalog_for_item
    from cs2career.career.skin_crafts import normalize_attachments
    proposed = {**item, 'appearance_paint': paint, 'paint': paint}
    try:
        normalize_attachments(item.get('stickers', []), core['def'], sticker_catalog_for_item(proposed))
    except ValueError as exc:
        raise ValueError('现有贴纸不适合新涂装的模型，请先调整或移除贴纸：' + str(exc)) from exc
    # Preserve economic identity, money, inventory membership and attachments.
    # Native export reads these explicit appearance fields before catalog defaults.
    item.update(appearance_paint=paint, paint=paint, wear=float(wear), seed=seed,
                appearance_name=finish.get('name_zh') or finish.get('name_en'))
    item.pop('hash', None)
    return {'reason': '外观已保存。装备后，下次进入 CS2 应用；库存估值和贴纸未改变。',
            'item': deepcopy(item), 'expected_hash': fingerprint(item)}
