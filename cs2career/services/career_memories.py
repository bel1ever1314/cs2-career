"""Save-bound memories and handwritten Major keepsakes (career only)."""
from copy import deepcopy
import base64
import math
import re
import struct
from uuid import uuid4

KEY='pixel_life_v1'


def saved(state):
    return state.career.incident_state.get(KEY, {})


def invitations(state):
    c,s=state.career,state.season
    team=c.my_team(s.teams) if c.exists else None
    if not team: return []
    return [dict(id=f'{s.year}:{e["id"]}',event=e['name'],event_id=e['id'],year=s.year,
                 team=team['name'],player=c.player_name,date=s.date,strokes=None)
            for e in s.events if e.get('type')=='major' and team['name'] in e.get('field',[])]


def autographs(state):
    rows=deepcopy(saved(state).get('autographs',[]))
    known={r['id'] for r in rows}
    rows.extend(r for r in invitations(state) if r['id'] not in known)
    return rows


def pending(state):
    return next((r for r in autographs(state) if not r.get('strokes')),None)


def pause_reason(state):
    return '你已随队进入 Major 正赛，请先到“我的生涯 → Major 签名”亲手签署纪念贴纸。' if getattr(state,'memories_client',False) and pending(state) else ''


def reconcile(state):
    new=autographs(state)
    if new!=saved(state).get('autographs',[]):
        state.career.incident_state.setdefault(KEY,{})['autographs']=new


def projection(state):
    store=saved(state)
    return {'autographs':autographs(state),'photos':deepcopy(store.get('photos',[])),
            'sketches':deepcopy(store.get('sketches',[])),
            'memories':deepcopy(state.career.log[-100:]),'pending':pending(state),
            'note':'手写纪念签名与自制贴纸在生涯内展示，保存在本地生涯存档中。'}


def strokes(value):
    if not isinstance(value,list) or not 1<=len(value)<=120: raise ValueError('请亲手写下签名，最多 120 笔。')
    out=[];total=0;length=0
    for stroke in value:
        if not isinstance(stroke,list) or not 2<=len(stroke)<=1500: raise ValueError('笔画数据无效。')
        line=[]
        for point in stroke:
            if not isinstance(point,list) or len(point)!=2 or any(type(n) not in (float,int) or not math.isfinite(n) or not 0<=n<=1 for n in point):
                raise ValueError('笔画坐标无效。')
            if line: length+=math.dist(point,line[-1])
            line.append(list(point))
        out.append(line);total+=len(line)
    if total>12000 or length<.1: raise ValueError('请完整签署后保存，笔画总点数上限为 12000。')
    return out


def command(state, action, body):
    from .business import guard_revision
    guard_revision(state,body)
    if not state.career.exists: raise ValueError('请先创建生涯。')
    reconcile(state)
    store=state.career.incident_state.setdefault(KEY,{})
    if action=='sign':
        target=next((r for r in store.get('autographs',[]) if r['id']==body.get('id')),None)
        if not target: raise ValueError('没有这份 Major 参赛邀请。')
        if target.get('strokes'): raise ValueError('这份纪念签名已收藏，不能重新签署。')
        target['strokes']=strokes(body.get('strokes'));target['signed_date']=state.season.date
        return {'reason':'亲笔签名已永久收入生涯收藏。现在可以继续推进。'}
    if action=='sketch':
        collection=store.setdefault('sketches',[])
        if len(collection)>=50: raise ValueError('自制贴纸最多保存 50 张。')
        name=body.get('name','')
        if not isinstance(name,str):raise ValueError('请输入贴纸名称。')
        name=name.strip()
        if not 1<=len(name)<=40: raise ValueError('请输入 1 至 40 字的名称。')
        backing=body.get('backing','transparent')
        if backing not in ('transparent','paper','gold','dark'): raise ValueError('请选择现有底板。')
        entry={'id':uuid4().hex,'name':name,'strokes':strokes(body.get('strokes')),'backing':backing,'date':state.season.date}
        collection.append(entry)
        return {'reason':'自制贴纸已保存到生涯收藏。','sketch':deepcopy(entry)}
    if action=='attach':
        from .appearance_editor import _item, fingerprint
        item=_item(state,body.get('id'))
        if fingerprint(item)!=body.get('expected_hash'): raise ValueError('库存外观已变化，请重新打开。')
        choices=body.get('placements')
        ids={r['id'] for r in store.get('sketches',[])}
        if not isinstance(choices,list) or len(choices)>5: raise ValueError('最多放置 5 张自制贴纸。')
        clean=[]
        for r in choices:
            if not isinstance(r,dict) or r.get('id') not in ids: raise ValueError('请使用自己的贴纸收藏。')
            for k,lo,hi in (('x',0,1),('y',0,1),('rotation',-360,360),('scale',.05,.6)):
                n=r.get(k)
                if type(n) not in (float,int) or not math.isfinite(n) or not lo<=n<=hi: raise ValueError('贴纸位置、旋转或大小无效。')
            clean.append({k:r[k] for k in ('id','x','y','rotation','scale')})
        item['pixel_stickers']=clean
        return {'reason':'自制贴纸布局已保存，仅用于生涯内展示。原生 CS2 贴纸保持不变。'}
    if action=='photo':
        photos=store.setdefault('photos',[])
        if len(photos)>=30: raise ValueError('相册已保存 30 张照片。')
        value=body.get('image','')
        if not isinstance(value,str) or not value.startswith('data:image/png;base64,') or len(value)>600000: raise ValueError('照片格式或大小无效。')
        try: data=base64.b64decode(value.split(',',1)[1],validate=True)
        except ValueError: raise ValueError('照片编码无效。') from None
        if data[:8]!=b'\x89PNG\r\n\x1a\n' or len(data)<32: raise ValueError('请使用游戏内相机拍照。')
        width,height=struct.unpack('>II',data[16:24])
        if not 1<=width<=1920 or not 1<=height<=1080: raise ValueError('照片分辨率过大。')
        caption=body.get('caption','')
        if not isinstance(caption,str) or len(caption)>100: raise ValueError('照片说明最多 100 字。')
        photos.append({'id':uuid4().hex,'image':value,'caption':caption,'date':state.season.date,'team':(state.career.my_team(state.season.teams) or {}).get('name','')})
        return {'reason':'照片已收入相册，并随生涯存档保存。'}
    raise ValueError('没有这个纪念收藏操作。')
