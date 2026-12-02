"""Read-only appearance proposals. Never imports prices, ownership or cookies."""
from functools import lru_cache
import gzip
import json
import math
import re
from urllib.parse import urlsplit, parse_qs, urlencode
from urllib.request import Request, urlopen, HTTPRedirectHandler, build_opener


@lru_cache(maxsize=1)
def goods():
    from cs2career.paths import data_file
    with gzip.open(data_file('appearance_buff.json.gz'),'rt',encoding='utf-8') as handle:
        return json.load(handle)['items']


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def propose(item, value):
    from .appearance_editor import catalog
    from cs2career.career.skins import _item_core
    url=urlsplit(value.strip())
    if url.scheme!='https' or url.hostname!='buff.163.com' or url.port not in (None,443) or url.username or url.password:
        raise ValueError('请粘贴 https://buff.163.com 的公开商品或单件分享链接。')
    query=parse_qs(url.query)
    match=re.fullmatch(r'/goods/(\d+)/?',url.path)
    if not match and url.path not in ('/market/item_detail','/market/csgo/item_detail'):
        raise ValueError('暂不能识别这个链接，请使用 BUFF 商品详情或单件分享链接。')
    ident=match[1] if match else (query.get('goods_id') or [''])[0]
    row=goods().get(ident)
    if not row:
        raise ValueError('本地目录中没有这件外观的唯一对应关系，请按名称手动选择。')
    if row['def']!=_item_core(item)['def']:
        raise ValueError('链接中的武器与当前库存不同，不能跨武器套用涂装。')
    finish=catalog()['items'][f"{row['def']}:{row['paint']}"]
    out={**row,'wear':None,'seed':None,'precise':False,
         'note':'已识别涂装。商品链接不包含单件精确磨损与模板，现有参数暂时保留。'}
    order=(query.get('sell_order_id') or [''])[0]
    if order:
        if not re.fullmatch(r'[A-Za-z0-9_-]{1,64}',order):
            raise ValueError('单件编号格式无效。')
        endpoint='https://buff.163.com/api/market/goods/sell_order?'+urlencode({'game':'csgo','goods_id':ident,'sell_order_id':order,'page_num':1})
        try:
            with build_opener(NoRedirect).open(Request(endpoint,headers={'User-Agent':'CS2Career-appearance-import','Accept':'application/json'}),timeout=8) as response:
                raw=response.read(1024*1024+1)
            if len(raw)>1024*1024: raise ValueError('响应过大。')
            payload=json.loads(raw)
            if payload.get('code')!='OK': raise ValueError('此单件需要登录或已下架。')
            exact=next((r for r in payload.get('data',{}).get('items',[]) if str(r.get('id'))==order),None)
            if exact is None: raise ValueError('公开响应中没有指定单件。')
            asset=exact.get('asset_info',{})
            info=asset.get('info',{})
            wear=float(asset.get('paintwear',info.get('paintwear')));seed=int(info['paintseed'])
            lo=finish.get('wear_min') or 0;hi=finish.get('wear_max') if finish.get('wear_max') is not None else 1
            if not math.isfinite(wear) or not lo<=wear<=hi or not 0<=seed<=1000: raise ValueError('参数超出范围。')
            out.update(wear=wear,seed=seed,precise=True,note='已读取指定单件的公开磨损与模板。保存前请核对，不改变库存价格或贴纸。')
        except (OSError,ValueError,KeyError,TypeError) as exc:
            out['note']='涂装已识别，但无法公开读取这件物品的精确参数。请手动填写磨损和模板；不会取用浏览器登录信息。'
    return out
