"""Build a compact, attributed offline sticker/link index from public catalogs."""
import argparse
import gzip
import hashlib
import json
from pathlib import Path

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--english',type=Path,required=True);p.add_argument('--chinese',type=Path,required=True)
    p.add_argument('--buff',type=Path,required=True);p.add_argument('--output',type=Path,required=True)
    a=p.parse_args()
    en=json.loads(a.english.read_text('utf-8'));zh={r['id']:r for r in json.loads(a.chinese.read_text('utf-8'))}
    rows={};names={}
    for r in en:
        kit=int(r['def_index'])
        if kit<=0 or str(kit) in rows: raise ValueError('Invalid/duplicate sticker kit')
        row={'def':kit,'name':zh.get(r['id'],r)['name'],'name_en':r['name'],
             'market_hash_name':r.get('market_hash_name'),'image':r.get('image','')}
        rows[str(kit)]=row
        if row['market_hash_name']:names.setdefault(row['market_hash_name'],[]).append(kit)
    buff={str(goods):names[name][0] for name,goods in json.loads(a.buff.read_text('utf-8')).items()
          if int(goods)>0 and len(names.get(name,[]))==1}
    value={'schema_version':1,'items':rows,'buff':buff,'sources':[
        {'url':'https://github.com/ByMykel/CSGO-API','license':'MIT','files':{
            'en/stickers.json':hashlib.sha256(a.english.read_bytes()).hexdigest(),
            'zh-CN/stickers.json':hashlib.sha256(a.chinese.read_bytes()).hexdigest()}},
        {'url':'https://github.com/EricZhu-42/SteamTradingSite-ID-Mapper','license':'CC-BY-4.0',
         'changes':'Only uniquely matched sticker goods retained; keyed by BUFF goods ID.',
         'sha256':hashlib.sha256(a.buff.read_bytes()).hexdigest()}]}
    with gzip.open(a.output,'wt',encoding='utf-8') as f:json.dump(value,f,ensure_ascii=False,separators=(',',':'))
    print(json.dumps({'kits':len(rows),'buff_goods':len(buff),'steam_names':len(names),'bytes':a.output.stat().st_size}))

if __name__=='__main__':main()
