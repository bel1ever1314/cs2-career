"""Offline sticker search and BUFF/Steam proposals; never purchases or writes a save."""
from functools import lru_cache
import gzip
import hashlib
import json
from pathlib import Path
import re
import tempfile
import os
from urllib.parse import urlsplit, unquote, parse_qs
from urllib.request import Request, build_opener, HTTPRedirectHandler

@lru_cache(maxsize=1)
def catalog():
    from cs2career.paths import data_file
    with gzip.open(data_file('sticker_links.json.gz'),'rt',encoding='utf-8') as f:return json.load(f)

@lru_cache(maxsize=1)
def steam_names():
    result={}
    for row in catalog()['items'].values():
        if row.get('market_hash_name'):result.setdefault(row['market_hash_name'],[]).append(row['def'])
    return result

def kit(value):
    if type(value) is not int or str(value) not in catalog()['items']:raise ValueError('贴纸不在已核对的原生目录中。')
    return dict(catalog()['items'][str(value)])

def augment(known, attachments):
    """Only trusted native definitions enter validation; never accept item-owned metadata."""
    have={r['def'] for r in known['stickers']};extra=[]
    for r in attachments if isinstance(attachments,list) else []:
        value=r.get('def') if isinstance(r,dict) else None
        if type(value) is int and value not in have:
            try:extra.append(kit(value));have.add(value)
            except ValueError:pass  # The normal native validator rejects unknown IDs.
    return {**known,'stickers':[*known['stickers'],*extra]} if extra else known

def search(query='',page=1):
    if not isinstance(query,str) or len(query)>100:raise ValueError('搜索词最多 100 字。')
    if type(page) is not int or not 1<=page<=1000:raise ValueError('页码无效。')
    words=query.casefold().split()
    rows=[r for r in catalog()['items'].values() if all(w in (r['name']+' '+r['name_en']+' '+str(r['def'])).casefold() for w in words)]
    return {'rows':rows[(page-1)*60:page*60],'page':page,'pages':max(1,(len(rows)+59)//60),'total':len(rows)}

def from_link(value):
    if not isinstance(value,str) or not 1<=len(value.strip())<=4096:raise ValueError('请粘贴一个贴纸商品链接。')
    try:
        u=urlsplit(value.strip())
        valid=u.scheme=='https' and u.port in (None,443) and not u.username and not u.password
    except ValueError:valid=False
    if not valid:raise ValueError('请使用完整的 HTTPS 贴纸商品链接。')
    if u.hostname in ('steamcommunity.com','www.steamcommunity.com'):
        match=re.fullmatch(r'/market/listings/730/([^/]+)/?',u.path)
        if not match:raise ValueError('请使用 Steam 社区市场的 CS2 贴纸商品页。')
        name=unquote(match[1],errors='strict')
        matches=steam_names().get(name,[])
        if len(matches)!=1:raise ValueError('没有找到唯一的原生贴纸；请检查商品类型，或使用名称搜索。')
        row=kit(matches[0]);source='Steam'
    elif u.hostname=='buff.163.com':
        match=re.fullmatch(r'/goods/([0-9]+)/?',u.path)
        if match:goods=match[1]
        elif u.path in ('/market/item_detail','/market/csgo/item_detail'):
            ids=parse_qs(u.query).get('goods_id',[])
            if len(ids)!=1 or not re.fullmatch(r'[0-9]+',ids[0]):raise ValueError('BUFF 商品编号无效。')
            goods=ids[0]
        else:raise ValueError('请使用 BUFF 商品详情链接，或带 goods_id 的分享链接。')
        ident=catalog()['buff'].get(goods)
        if ident is None:raise ValueError('这个商品没有唯一的贴纸对应关系。皮肤、胶囊不能当作贴纸导入；也可按名称搜索。')
        row=kit(ident);source='BUFF'
    else:raise ValueError('只支持 buff.163.com 和 steamcommunity.com 的贴纸商品链接。')
    return {'sticker':row,'source':source,'note':'已识别贴纸。确认名称后添加到编辑草稿，再保存到这件武器；不会购买商品或修改库存估值。'}

class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self,req,fp,code,msg,headers,newurl):return None

def image_path(ident):
    row=kit(ident)
    from cs2career.paths import save_root
    u=urlsplit(row['image'])
    if u.scheme!='https' or u.hostname not in ('cdn.steamstatic.com','community.akamai.steamstatic.com','community.cloudflare.steamstatic.com','community.steamstatic.com','cdn.cloudflare.steamstatic.com'):
        raise ValueError('此贴纸暂无可信预览图。')
    root=save_root().parent/'sticker-cache';root.mkdir(parents=True,exist_ok=True)
    target=root/(hashlib.sha256(row['image'].encode()).hexdigest()+'.png')
    if not target.is_file():
        with build_opener(NoRedirect).open(Request(row['image'],headers={'User-Agent':'CS2Career-sticker-preview'}),timeout=10) as response:
            data=response.read(4*1024*1024+1)
        if len(data)>4*1024*1024 or not data.startswith(b'\x89PNG\r\n\x1a\n'):raise ValueError('贴纸预览图格式或大小无效。')
        fd,temp=tempfile.mkstemp(prefix='.sticker-',dir=root)
        try:
            with os.fdopen(fd,'wb') as f:f.write(data)
            os.replace(temp,target)
        finally:
            if os.path.exists(temp):os.unlink(temp)
    return str(target)
