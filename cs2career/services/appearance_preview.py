"""Offline native Godot recipes; never substitute thumbnails for UV textures."""
from functools import lru_cache
import json
from cs2career.paths import data_file


@lru_cache(maxsize=1)
def index():
    return json.loads(data_file('appearance_rendering.json').read_text('utf-8'))['items']


def asset(path):
    root = data_file('appearance').resolve()
    target = (root / path.lstrip('/')).resolve()
    if not target.is_relative_to(root) or not target.is_file():
        raise ValueError('这款涂装暂未内置完整预览素材，仍可保存参数并在 CS2 中查看。')
    return target


def material(path):
    value = json.loads(asset(path).read_text('utf-8'))
    return {'textures': {r['m_name']: str(asset(r['m_pValue'])) for r in value.get('m_textureParams', [])
                         if r['m_name'] in ('g_tColor', 'g_tPattern')},
            'floats': {r['m_name']:r['m_flValue'] for r in value.get('m_floatParams',[])},
            'flags': {r['m_name']:r['m_nValue'] for r in value.get('m_intParams',[])}}


def recipe(definition, paint):
    entry=index().get(f'{definition}:{paint}')
    if not entry:
        raise ValueError('这把武器暂无内置 3D 预览；外观和贴纸参数仍可编辑。')
    variant='body_legacy' if entry['legacy'] else 'body_hd'
    model=data_file('appearance_models') / entry['model'].rsplit('/',1)[1]
    if not model.is_file():raise ValueError('缺少本地枪模。')
    bases={name: material('/materials/'+name+'.vmat.json') for name in entry['base_materials'].get(variant,[])}
    painted=None
    if entry.get('material'):
        doc=json.loads(asset(entry['material']).read_text('utf-8'))
        target=next((r.get('m_strSpecificContainerMaterial') for p in doc.get('m_Points',[])
                     for a in p.get('m_vecCompositeMaterialAssemblyProcedures',[])
                     for r in a.get('m_vecCompositeInputContainers',[]) if r.get('m_strAlias')=='paint'),None)
        if target:painted=material(target)
    return {'model':str(model), 'legacy':entry['legacy'], 'bases':bases, 'paint':painted,
            'note':'真实枪模与本地纹理预览。特殊涂装、磨损和模板效果以 CS2 为准；贴纸位置请看布局示意。'}
